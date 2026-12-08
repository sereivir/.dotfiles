// Firefox AutoConfig: use the browser's Quit action, not a process signal.
(() => {
  const { Services } = globalThis;
  const runtime = Services.env.get("XDG_RUNTIME_DIR");
  if (!runtime) {
    return;
  }

  const request = Cc["@mozilla.org/file/local;1"].createInstance(Ci.nsIFile);
  request.initWithPath(`${runtime}/firefox-shutdown/request`);

  // Observers retain the timer until Firefox exits.
  const observer = {
    timer: null,
    lastRequest: 0,
    observe(subject, topic) {
      if (topic === "final-ui-startup") {
        Services.obs.removeObserver(this, topic);
        this.timer = Cc["@mozilla.org/timer;1"].createInstance(Ci.nsITimer);
        this.timer.initWithCallback(
          this,
          500,
          Ci.nsITimer.TYPE_REPEATING_SLACK
        );
      } else if (topic === "quit-application") {
        this.timer?.cancel();
        Services.obs.removeObserver(this, topic);
      }
    },
    notify() {
      try {
        if (!request.exists()) {
          return;
        }
        const timestamp = request.lastModifiedTime;
        // Ignore abandoned requests, including after a cancelled shutdown.
        if (timestamp === this.lastRequest || Date.now() - timestamp > 30000) {
          return;
        }
        this.lastRequest = timestamp;
        // Respect Firefox's normal prompts (e.g. unfinished downloads).
        Services.startup.quit(Ci.nsIAppStartup.eAttemptQuit);
      } catch (error) {
        console.error("Firefox shutdown integration:", error);
      }
    },
  };
  Services.obs.addObserver(observer, "final-ui-startup");
  Services.obs.addObserver(observer, "quit-application");
})();
