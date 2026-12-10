// Thin wrapper around EZVIZ's EZUIKit web player (loaded from unpkg in
// index.html) so Dart can drive it through `window.indoEzviz`.
// EZVIZ cameras stream H.265; EZUIKit decodes it with WebCodecs / WASM.
window.indoEzviz = {
  players: {},

  create(id, token, domain, url, audio, onEvent) {
    this.destroy(id);
    const el = document.getElementById(id);
    if (!el || !window.EZUIKit) {
      onEvent('error', JSON.stringify({ msg: 'EZUIKit not available' }));
      return;
    }
    const emit = (type, data) => onEvent(type, typeof data === 'string' ? data : JSON.stringify(data ?? ''));
    const player = new EZUIKit.EZUIKitPlayer({
      id,
      accessToken: token,
      url,
      template: 'simple',
      width: el.clientWidth || 640,
      height: el.clientHeight || 360,
      language: 'en',
      audio,
      env: { domain },
      handleSuccess: () => emit('success', ''),
      handleError: (e) => emit('error', e),
    });
    try {
      const E = EZUIKit.EZUIKitPlayer.EVENTS;
      player.on(E.firstFrameDisplay, () => emit('firstFrame', ''));
      player.on(E.videoInfo, (info) => emit('videoInfo', info));
    } catch (_) {}
    const resize = new ResizeObserver(() => {
      if (el.clientWidth && el.clientHeight) {
        try { player.resize(el.clientWidth, el.clientHeight); } catch (_) {}
      }
    });
    resize.observe(el);
    this.players[id] = { player, resize };
  },

  destroy(id) {
    const entry = this.players[id];
    if (!entry) return;
    delete this.players[id];
    entry.resize.disconnect();
    try { Promise.resolve(entry.player.destroy()).catch(() => {}); } catch (_) {}
  },

  sound(id, on) {
    const entry = this.players[id];
    if (!entry) return;
    try { Promise.resolve(on ? entry.player.openSound() : entry.player.closeSound()).catch(() => {}); } catch (_) {}
  },
};
