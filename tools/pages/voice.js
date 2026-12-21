// The voices of the hosted game: the browser's own speech engine, exactly the
// way template.html did it.  The stage waits for the same start/end events the
// local TTS server reports, so subtitles stay in step with the audio.
//
// A browser with no installed voices never fires `onstart`; a watchdog shows
// the line anyway and ends it on a reading estimate, so the game never stalls.
(function () {
  if (!('speechSynthesis' in window)) return;

  var voices = [];
  function load() {
    voices = speechSynthesis.getVoices() || [];
  }
  load();
  try {
    speechSynthesis.onvoiceschanged = load;
  } catch (error) {
    /* older engines */
  }

  function pick(lang) {
    var want = (lang || 'en').toLowerCase();
    var base = want.split('-')[0];
    var best = null;
    for (var i = 0; i < voices.length; i++) {
      var v = voices[i];
      var l = (v.lang || '').replace('_', '-').toLowerCase();
      if (l === want) return v;
      if (!best) {
        if (l.indexOf(base) === 0) best = v;
        else if (base === 'yue' && (l.indexOf('zh-hk') === 0 || l.indexOf('yue') === 0)) best = v;
        else if (base === 'yue' && l.indexOf('zh') === 0 && !best) best = v;
      }
    }
    return best;
  }

  var started = false;
  var ended = false;
  var watch = null;
  var fallback = null;

  function clear() {
    clearTimeout(watch);
    clearTimeout(fallback);
    watch = fallback = null;
  }

  function begin() {
    if (started) return;
    started = true;
    if (window.__bluevaseVoice.onStart) window.__bluevaseVoice.onStart();
  }

  function done() {
    if (ended) return;
    ended = true;
    clear();
    if (window.__bluevaseVoice.onEnd) window.__bluevaseVoice.onEnd();
  }

  window.__bluevaseVoice = {
    onStart: null,
    onEnd: null,

    canSpeak: function () {
      return true;
    },

    voiceCount: function () {
      return voices.length;
    },

    /* Does this engine own a voice for the language?  When it does not, a
       Chinese or Cantonese line is silent, so the stage speaks the English
       rendering instead of leaving the Emperor dumb. */
    hasVoice: function (lang) {
      return !!pick(lang);
    },

    speak: function (text, lang, rate, pitch) {
      if (!text) {
        begin();
        done();
        return;
      }
      try {
        speechSynthesis.cancel();
      } catch (error) {
        /* ignore */
      }
      started = false;
      ended = false;
      var u = new SpeechSynthesisUtterance(text);
      var v = pick(lang);
      if (v) u.voice = v;
      u.lang = lang || (v && v.lang) || 'en-US';
      u.rate = rate || 1.0;
      u.pitch = pitch || 1.0;
      u.volume = 1.0;
      u.onstart = begin;
      u.onend = done;
      u.onerror = function () {
        begin();
        done();
      };
      watch = setTimeout(function () {
        begin();
        fallback = setTimeout(done, Math.min(15000, 1200 + text.length * 65));
      }, 900);
      try {
        speechSynthesis.speak(u);
      } catch (error) {
        done();
      }
    },

    cancel: function () {
      try {
        speechSynthesis.cancel();
      } catch (error) {
        /* ignore */
      }
      begin();
      done();
    },
  };
})();
