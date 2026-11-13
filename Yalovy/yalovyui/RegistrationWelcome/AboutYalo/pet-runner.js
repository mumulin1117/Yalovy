/* Yalovy corgi artwork and gait, retained from the approved interaction preview. */
(function () {
  'use strict';

  window.makePetRunner = function makePetRunner(canvas, options) {
    options = options || {};
    var ctx = canvas.getContext('2d', { alpha: true });
    if (!ctx) return null;
    var speed = Number.isFinite(options.speed) ? Math.max(0.15, options.speed) : 1;
    var accent = options.accent || '#c7f53d';
    var motion = window.matchMedia('(prefers-reduced-motion: reduce)');
    var paused = !!options.paused, disposed = false, phase = 0, previous = 0, request = 0, direction = 1;
    var width = 180, height = 112, ratio = 1;
    var TAU = Math.PI * 2;
    var ink = '#765237', cream = '#fff2da', orange = '#dfa368';

    function path(points, fill, stroke, lineWidth) {
      ctx.beginPath();
      points();
      if (fill) { ctx.fillStyle = fill; ctx.fill(); }
      if (stroke) { ctx.strokeStyle = stroke; ctx.lineWidth = lineWidth || 1.45; ctx.stroke(); }
    }
    function ellipse(x, y, rx, ry, fill, rotation) {
      ctx.beginPath();
      ctx.ellipse(x, y, rx, ry, rotation || 0, 0, TAU);
      ctx.fillStyle = fill; ctx.fill();
    }
    function line(points, color, size) {
      path(points, null, color, size);
    }
    function clamp(n, lo, hi) { return Math.max(lo, Math.min(hi, n)); }
    function smooth(n) { return n * n * (3 - 2 * n); }

    function resize() {
      var rect = canvas.getBoundingClientRect();
      width = rect.width || 180; height = rect.height || 112;
      ratio = Math.min(window.devicePixelRatio || 1, 3);
      canvas.width = Math.max(1, Math.round(width * ratio));
      canvas.height = Math.max(1, Math.round(height * ratio));
      draw(phase);
    }

    // An IK leg keeps each planted paw on the ground while the torso bounds.
    // During its recovery stroke the paw curls upward and sweeps forward.
    function leg(x, y, p, front, far) {
      p = ((p % 1) + 1) % 1;
      var stance = 0.43;
      var footX, footY, rotation;
      if (p < stance) {
        var n = p / stance;
        footX = x + 17 - n * 34;
        footY = 127;
        rotation = -0.10 + n * 0.17;
      } else {
        var n = (p - stance) / (1 - stance);
        footX = x - 17 + smooth(n) * 34;
        footY = 127 - Math.sin(n * Math.PI) * 23;
        rotation = Math.sin(n * TAU - 0.4) * 0.48;
      }
      var dx = footX - x, dy = footY - y;
      var distance = Math.max(1, Math.hypot(dx, dy));
      var upper = front ? 20 : 22, lower = front ? 20 : 19;
      var cos = clamp((upper * upper + distance * distance - lower * lower) / (2 * upper * distance), -1, 1);
      var angle = Math.atan2(dy, dx) + (front ? 1 : -1) * Math.acos(cos);
      var kneeX = x + Math.cos(angle) * upper;
      var kneeY = y + Math.sin(angle) * upper;
      var coat = far ? '#bf8753' : orange;
      var paw = far ? '#e8d6b9' : cream;
      ctx.lineCap = 'round'; ctx.lineJoin = 'round';
      // The dark, slightly wider under-stroke is a soft continuous outline.
      line(function () { ctx.moveTo(x, y); ctx.quadraticCurveTo(kneeX, kneeY, footX, footY - 4); }, far ? '#9e744e' : ink, front ? 12.6 : 14.2);
      line(function () { ctx.moveTo(x, y); ctx.quadraticCurveTo(kneeX, kneeY, footX, footY - 4); }, coat, front ? 10 : 11.6);
      line(function () { ctx.moveTo(kneeX * 0.38 + footX * 0.62, kneeY * 0.38 + (footY - 4) * 0.62); ctx.lineTo(footX, footY - 4); }, paw, front ? 9.5 : 10.4);
      ctx.save(); ctx.translate(footX + 2, footY - 3); ctx.rotate(rotation);
      path(function () {
        ctx.moveTo(-5.5, -3); ctx.bezierCurveTo(-3, -6.5, 3.5, -6, 6.5, -3.3);
        ctx.quadraticCurveTo(10, -1.4, 8, 1.4); ctx.quadraticCurveTo(1, 3, -5, 1.1); ctx.closePath();
      }, paw, far ? '#a7825f' : ink, 1.15);
      if (!far) line(function () { ctx.moveTo(4.2, -0.8); ctx.lineTo(4.4, 1); }, '#c8ae89', 0.8);
      ctx.restore();
    }

    function draw(t) {
      if (disposed) return;
      ctx.setTransform(ratio, 0, 0, ratio, 0, 0);
      ctx.clearRect(0, 0, width, height);
      // A common viewBox makes the same runner work in narrow iPhones or a wide card.
      var scale = Math.min(width / 240, height / 150);
      ctx.translate((width - 240 * scale) / 2, (height - 150 * scale) / 2);
      ctx.scale(scale, scale);
      ctx.lineCap = 'round'; ctx.lineJoin = 'round';
      var a = t * TAU;
      var flight = Math.pow(Math.max(0, Math.sin(a - 0.2)), 1.4);
      var bob = -6.8 * flight + 1.5 * Math.sin(2 * a + 0.4);
      var squash = Math.sin(a + 0.6);

      // The dog stays in place; the little floor dashes and settling dust travel left.
      ellipse(127, 132, 53 - flight * 10, 3.1 - flight * 0.8, 'rgba(46,54,18,.12)');
      for (var i = 0; i < 4; i++) {
        var trail = ((t * 1.9 + i * 0.27) % 1 + 1) % 1;
        var gx = 45 + (1 - trail) * 149;
        ctx.globalAlpha = Math.sin(trail * Math.PI) * 0.24;
        line(function () { ctx.moveTo(gx, 137 + (i % 2) * 4); ctx.lineTo(gx + 9 + i * 2, 137 + (i % 2) * 4); }, '#a6b66e', 1.25);
      }
      ctx.globalAlpha = 1;
      for (var d = 0; d < 5; d++) {
        var dust = ((t * 1.6 + d * 0.209) % 1 + 1) % 1;
        ctx.globalAlpha = Math.pow(1 - dust, 1.5) * 0.48;
        ellipse(83 - dust * 42 + (d % 2) * 6, 128 - Math.sin(dust * Math.PI) * (7 + d * 1.4), 1.3 + dust * 0.8, 0.9 + dust * 0.6, '#c3caa8');
      }
      ctx.globalAlpha = 1;

      // Rear limbs are staggered, rather than mirrored, so the gallop has depth.
      leg(91, 97 + bob, t + 0.16, false, true);
      leg(150, 96 + bob, t + 0.64, true, true);

      ctx.save(); ctx.translate(0, bob);
      // A springy, cream-tipped tail counterbalances the head on every bound.
      ctx.save(); ctx.translate(77, 80); ctx.rotate(-0.08 + Math.sin(a + 0.7) * 0.17);
      path(function () {
        ctx.moveTo(3, 1); ctx.bezierCurveTo(-9, -4, -14, -17, -28, -18);
        ctx.lineTo(-23, -12); ctx.lineTo(-31, -14); ctx.quadraticCurveTo(-28, -1, -14, 5);
        ctx.quadraticCurveTo(-6, 10, 3, 7); ctx.closePath();
      }, orange, ink, 1.5);
      path(function () {
        ctx.moveTo(-18, -15); ctx.quadraticCurveTo(-23, -18, -28, -18);
        ctx.lineTo(-23, -12); ctx.lineTo(-31, -14); ctx.quadraticCurveTo(-29, -7, -23, -3);
        ctx.lineTo(-22, -9); ctx.lineTo(-17, -8); ctx.closePath();
      }, cream);
      ctx.restore();

      // Long, low corgi torso, subtly stretched at takeoff and compressed on landing.
      ctx.save(); ctx.translate(120, 88); ctx.scale(1 + squash * 0.024, 1 - squash * 0.045); ctx.translate(-120, -88);
      path(function () {
        ctx.moveTo(74, 81); ctx.bezierCurveTo(76, 66, 97, 65, 113, 69);
        ctx.bezierCurveTo(130, 73, 146, 68, 155, 72); ctx.bezierCurveTo(166, 77, 172, 90, 163, 101);
        ctx.bezierCurveTo(152, 113, 129, 106, 111, 107); ctx.bezierCurveTo(92, 111, 73, 103, 72, 92);
        ctx.quadraticCurveTo(71, 86, 74, 81); ctx.closePath();
      }, orange, ink, 1.55);
      path(function () {
        ctx.moveTo(76, 90); ctx.bezierCurveTo(88, 103, 103, 101, 118, 99);
        ctx.bezierCurveTo(138, 97, 146, 93, 151, 82); ctx.lineTo(161, 85);
        ctx.bezierCurveTo(172, 98, 154, 111, 137, 107); ctx.quadraticCurveTo(118, 106, 109, 108);
        ctx.bezierCurveTo(89, 110, 76, 103, 76, 90); ctx.closePath();
      }, cream);
      // Small fur notches avoid a flat capsule silhouette.
      line(function () { ctx.moveTo(91, 75); ctx.quadraticCurveTo(96, 72, 101, 75); }, '#eebd87', 1.7);
      line(function () { ctx.moveTo(131, 77); ctx.quadraticCurveTo(138, 75, 143, 77); }, '#eebd87', 1.4);
      ctx.restore();
      ctx.restore();

      leg(88, 98 + bob, t + 0.04, false, false);
      leg(151, 96 + bob, t + 0.52, true, false);

      ctx.save(); ctx.translate(157, 75 + bob); ctx.rotate(Math.sin(a - 0.65) * 0.045); ctx.translate(-157, -75);
      // The back ear is warm in shadow, the nearer ear flicks with the stride.
      path(function () {
        ctx.moveTo(166, 54); ctx.quadraticCurveTo(173, 40, 184, 32);
        ctx.quadraticCurveTo(187, 45, 180, 58); ctx.closePath();
      }, '#c48d58', ink, 1.45);
      ctx.save(); ctx.translate(158, 53); ctx.rotate(Math.sin(a + 0.8) * 0.095); ctx.translate(-158, -53);
      path(function () {
        ctx.moveTo(150, 59); ctx.quadraticCurveTo(148, 43, 153, 28);
        ctx.quadraticCurveTo(166, 34, 173, 51); ctx.closePath();
      }, orange, ink, 1.55);
      path(function () { ctx.moveTo(154, 47); ctx.lineTo(155, 35); ctx.quadraticCurveTo(163, 40, 165, 49); ctx.closePath(); }, '#e6b6a0');
      ctx.restore();

      path(function () {
        ctx.moveTo(151, 58); ctx.bezierCurveTo(157, 48, 174, 47, 183, 56);
        ctx.quadraticCurveTo(190, 63, 189, 72); ctx.quadraticCurveTo(199, 71, 207, 77);
        ctx.quadraticCurveTo(217, 86, 203, 92); ctx.bezierCurveTo(192, 97, 182, 93, 176, 93);
        ctx.bezierCurveTo(161, 98, 150, 87, 148, 75); ctx.quadraticCurveTo(146, 65, 151, 58); ctx.closePath();
      }, orange, ink, 1.55);
      // Distinctive ivory blaze, cheeks and soft muzzle.
      path(function () {
        ctx.moveTo(171, 50); ctx.quadraticCurveTo(169, 63, 175, 73);
        ctx.quadraticCurveTo(167, 75, 159, 83); ctx.quadraticCurveTo(165, 98, 180, 92);
        ctx.quadraticCurveTo(194, 98, 205, 90); ctx.quadraticCurveTo(214, 86, 207, 79);
        ctx.quadraticCurveTo(198, 72, 187, 76); ctx.quadraticCurveTo(181, 60, 177, 51); ctx.closePath();
      }, cream);
      ellipse(177.5, 68, 3.1, 3.8, '#39362b', -0.07);
      ellipse(178.3, 66.8, 0.9, 1.1, '#fffef5');
      line(function () { ctx.moveTo(174, 61.2); ctx.quadraticCurveTo(177, 59.9, 180, 61.2); }, '#aa7449', 1.25);
      ellipse(188.5, 79.8, 4.1, 2.4, '#ebc4a8', 0.03);
      path(function () { ctx.moveTo(203, 76); ctx.quadraticCurveTo(210, 75, 211, 80); ctx.quadraticCurveTo(209, 84, 204, 82); ctx.quadraticCurveTo(201, 80, 203, 76); }, '#454135');
      ellipse(206, 77.6, 1.8, 0.65, 'rgba(255,255,255,.27)');
      line(function () { ctx.moveTo(203, 84.1); ctx.quadraticCurveTo(195, 89.8, 188, 85); }, '#8e6648', 1.35);
      // A tiny flopping tongue is enough personality at 180 CSS pixels.
      ctx.save(); ctx.translate(195.5, 87); ctx.rotate(Math.sin(a + 0.35) * 0.22);
      path(function () { ctx.moveTo(-2.7, -0.6); ctx.lineTo(3.9, -0.2); ctx.lineTo(3.5, 5); ctx.quadraticCurveTo(0, 9, -2.7, 4.3); ctx.closePath(); }, '#e58c8c', '#b6746e', 0.8);
      line(function () { ctx.moveTo(0.9, 0.7); ctx.lineTo(0.6, 4.7); }, '#c97678', 0.7);
      ctx.restore();
      // Lime fabric collar and a little enamel tag connect the pet to Yalovy.
      line(function () { ctx.moveTo(151.8, 81); ctx.quadraticCurveTo(155, 89.5, 165.5, 92.8); }, '#789a35', 8.4);
      line(function () { ctx.moveTo(152.4, 80.3); ctx.quadraticCurveTo(155.5, 88.7, 165.6, 91.7); }, accent, 5.8);
      ellipse(161.2, 94.5, 3.4, 4, '#e1bd63', -0.27);
      ellipse(160.7, 93.5, 1.2, 1.5, '#fff0b7', -0.27);
      ctx.restore();
      if (typeof options.onFrame === 'function') options.onFrame({ phase: (t % 1 + 1) % 1, reducedMotion: motion.matches });
    }

    function tick(now) {
      request = 0;
      if (disposed) return;
      if (previous && !paused && !motion.matches && !document.hidden) {
        phase += Math.min(now - previous, 50) / 620 * speed * direction;
      }
      previous = now;
      draw(phase);
      if (!paused && !motion.matches && !document.hidden) request = requestAnimationFrame(tick);
    }
    function resume() {
      previous = 0;
      if (request) cancelAnimationFrame(request);
      request = 0;
      if (!disposed) {
        draw(phase);
        if (!paused && !motion.matches && !document.hidden) request = requestAnimationFrame(tick);
      }
    }
    var observer = typeof ResizeObserver !== 'undefined' ? new ResizeObserver(resize) : null;
    if (observer) observer.observe(canvas);
    else window.addEventListener('resize', resize);
    if (motion.addEventListener) motion.addEventListener('change', resume);
    else motion.addListener(resume);
    document.addEventListener('visibilitychange', resume);
    resize(); resume();
    return {
      getPhase: function () { return (phase % 1 + 1) % 1; },
      setPhase: function (value) {
        if (Number.isFinite(value)) { phase = (value % 1 + 1) % 1; resume(); }
      },
      setDirection: function (value) { direction = value < 0 ? -1 : 1; },
      setSpeed: function (value) { if (Number.isFinite(value)) speed = Math.max(0.15, Math.min(value, 3)); },
      setPaused: function (value) { paused = !!value; resume(); },
      destroy: function () {
        if (disposed) return;
        disposed = true;
        if (request) cancelAnimationFrame(request);
        if (observer) observer.disconnect(); else window.removeEventListener('resize', resize);
        if (motion.removeEventListener) motion.removeEventListener('change', resume); else motion.removeListener(resume);
        document.removeEventListener('visibilitychange', resume);
        ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.clearRect(0, 0, canvas.width, canvas.height);
      }
    };
  };
})();

