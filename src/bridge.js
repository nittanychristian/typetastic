(() => {
  const key = "typetastic.v1";
  let saved = null;
  let storageAvailable = true;
  try {
    saved = JSON.parse(localStorage.getItem(key));
  } catch {
    storageAvailable = false;
  }
  const app = Elm.Main.init({
    node: document.getElementById("app"),
    flags: { saved, storageAvailable },
  });
  app.ports.save.subscribe((value) => {
    try {
      localStorage.setItem(key, JSON.stringify(value));
      app.ports.storageStatus.send(true);
    } catch {
      app.ports.storageStatus.send(false);
    }
  });
  let audio;
  app.ports.tone.subscribe((kind) => {
    try {
      audio ||= new (window.AudioContext || window.webkitAudioContext)();
      audio.resume();
      const oscillator = audio.createOscillator();
      const gain = audio.createGain();
      oscillator.type = "sine";
      oscillator.frequency.value = kind === "correct" ? 560 : 180;
      gain.gain.setValueAtTime(0.035, audio.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, audio.currentTime + 0.08);
      oscillator.connect(gain);
      gain.connect(audio.destination);
      oscillator.start();
      oscillator.stop(audio.currentTime + 0.08);
    } catch {
      /* Audio is optional. */
    }
  });
  setInterval(() => app.ports.clock.send(performance.now()), 100);
  const pause = () => app.ports.interrupted.send(null);
  window.addEventListener("blur", pause);
  document.addEventListener("visibilitychange", () => {
    if (document.hidden) pause();
  });
  document.addEventListener("keydown", (event) => {
    const typing = document.querySelector('[data-typing="active"]');
    const editing = /^(INPUT|TEXTAREA|SELECT)$/.test(event.target.tagName);
    if (!typing || editing || event.ctrlKey || event.metaKey || event.altKey)
      return;
    if (event.key === " " || event.key === "Backspace") event.preventDefault();
    app.ports.keystroke.send({
      key: event.key,
      repeat: event.repeat,
      time: performance.now(),
    });
  });
})();
