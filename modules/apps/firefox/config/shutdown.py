"""Hold a logind delay inhibitor while Firefox saves on normal shutdown."""

import asyncio
import os
from pathlib import Path
import time

from dbus_next import BusType, Message, MessageType
from dbus_next.aio import MessageBus


def firefox_processes():
    """Select only this user's Firefox parent processes, never content workers."""
    result = set()
    for entry in Path("/proc").iterdir():
        if not entry.name.isdecimal():
            continue
        try:
            if entry.stat().st_uid != os.getuid():
                continue
            executable = (entry / "exe").resolve().name
            args = (entry / "cmdline").read_bytes().split(b"\0")
            if executable in {"firefox", ".firefox-wrapped"} and b"-contentproc" not in args:
                result.add(int(entry.name))
        except (FileNotFoundError, PermissionError, ProcessLookupError):
            continue
    return result


async def main():
    request = Path(os.environ["XDG_RUNTIME_DIR"]) / "firefox-shutdown/request"
    request.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    request.unlink(missing_ok=True)
    bus = await MessageBus(
        bus_type=BusType.SYSTEM, negotiate_unix_fd=True
    ).connect()
    inhibitor = None
    quitting = None

    async def acquire():
        nonlocal inhibitor
        reply = await bus.call(Message(
            destination="org.freedesktop.login1",
            path="/org/freedesktop/login1",
            interface="org.freedesktop.login1.Manager",
            member="Inhibit",
            signature="ssss",
            body=["shutdown", "Firefox", "Saving browser windows and tabs", "delay"],
        ))
        if reply.message_type == MessageType.ERROR:
            raise RuntimeError(f"Cannot delay shutdown: {reply.body}")
        inhibitor = reply.unix_fds[reply.body[0]]

    async def quit_firefox():
        nonlocal inhibitor
        try:
            processes = firefox_processes()
            if not processes:
                return
            print(f"Asking Firefox to quit: {sorted(processes)}", flush=True)
            request.touch(mode=0o600)
            deadline = time.monotonic() + 25
            while processes and time.monotonic() < deadline:
                await asyncio.sleep(0.25)
                processes &= firefox_processes()
            if processes:
                print("Firefox did not exit within 25s; allowing shutdown.", flush=True)
            else:
                print("Firefox exited; allowing shutdown.", flush=True)
        finally:
            request.unlink(missing_ok=True)
            if inhibitor is not None:
                os.close(inhibitor)
                inhibitor = None

    def on_message(message):
        nonlocal quitting
        if (
            message.message_type == MessageType.SIGNAL
            and message.path == "/org/freedesktop/login1"
            and message.interface == "org.freedesktop.login1.Manager"
            and message.member == "PrepareForShutdown"
        ):
            if message.body[0]:
                if quitting is None or quitting.done():
                    quitting = asyncio.create_task(quit_firefox())
            else:
                # logind emits false when a shutdown is cancelled.
                async def reset():
                    if quitting is not None and not quitting.done():
                        quitting.cancel()
                        try:
                            await quitting
                        except asyncio.CancelledError:
                            pass
                    if inhibitor is None:
                        await acquire()

                asyncio.create_task(reset())

    bus.add_message_handler(on_message)
    reply = await bus.call(Message(
        destination="org.freedesktop.DBus",
        path="/org/freedesktop/DBus",
        interface="org.freedesktop.DBus",
        member="AddMatch",
        signature="s",
        body=[
            "type='signal',sender='org.freedesktop.login1',"
            "path='/org/freedesktop/login1',"
            "interface='org.freedesktop.login1.Manager',"
            "member='PrepareForShutdown'"
        ],
    ))
    if reply.message_type == MessageType.ERROR:
        raise RuntimeError(f"Cannot watch shutdown: {reply.body}")
    await acquire()
    print("Watching for shutdown/reboot requests.", flush=True)
    await bus.wait_for_disconnect()
    raise RuntimeError("System bus disconnected")


if __name__ == "__main__":
    asyncio.run(main())
