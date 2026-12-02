// hyper-boom - made by aning
// sparks fly out of the cursor every time you type
// `wow`   -> rainbow / green
// `shake` -> screen shake on / off (off by default)
// `boom`  -> sparks off / on

const GREEN = ['#00FF5F', '#00FF5F', '#8AE234', '#5FFF87', '#34E2E2', '#FCE94F'];
const RAINBOW = ['#FF5F5F', '#FCE94F', '#00FF5F', '#34E2E2', '#729FCF', '#FF5FD7', '#FFAF00'];

const MAX = 900;
const GRAVITY = 0.13;
const FADE = 0.955;
const howMany = () => 14 + Math.floor(Math.random() * 10);

const rgb = (hex) => [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));

// wow/shake/boom aren't real commands so the shell complains -> catch that and toggle instead
const typed = (word, out) => new RegExp(
  `${word}: command not found|command not found: ${word}|Unknown command '${word}'|` +
  `The term '${word}' is not recognized|'${word}' is not recognized as an internal or external command`
).test(out);

exports.middleware = (store) => (next) => (action) => {
  if (action.type === 'SESSION_ADD_DATA') {
    if (typed('wow', action.data)) return store.dispatch({ type: 'BOOM_WOW' });
    if (typed('shake', action.data)) return store.dispatch({ type: 'BOOM_SHAKE' });
    if (typed('boom', action.data)) return store.dispatch({ type: 'BOOM_TOGGLE' });
  }
  return next(action);
};

exports.reduceUI = (state, action) => {
  if (action.type === 'BOOM_WOW') return state.set('boomCalm', !state.boomCalm);
  if (action.type === 'BOOM_SHAKE') return state.set('boomShake', !state.boomShake);
  if (action.type === 'BOOM_TOGGLE') return state.set('boomOff', !state.boomOff);
  return state;
};

exports.mapTermsState = (state, map) =>
  Object.assign(map, { boomWow: !state.ui.boomCalm, boomShake: !!state.ui.boomShake, boomOff: !!state.ui.boomOff });

const pass = (uid, parent, props) =>
  Object.assign(props, { boomWow: parent.boomWow, boomShake: parent.boomShake, boomOff: parent.boomOff });
exports.getTermGroupProps = pass;
exports.getTermProps = pass;

exports.decorateTerm = (Term, { React, notify }) => class extends React.Component {
  constructor(props, context) {
    super(props, context);
    this.sparks = [];
    this.running = false;
    this.lastSpawn = 0;
    this.lastShake = 0;
    this.div = null;
    this.canvas = null;
    this.onDecorated = this.onDecorated.bind(this);
    this.onCursorMove = this.onCursorMove.bind(this);
    this.draw = this.draw.bind(this);
    this.resize = this.resize.bind(this);
  }

  onDecorated(term) {
    if (this.props.onDecorated) this.props.onDecorated(term);
    this.div = term ? term.termRef : null;
    if (!this.canvas) this.setup();
  }

  setup() {
    const c = document.createElement('canvas');
    Object.assign(c.style, { position: 'fixed', top: '0', left: '0', pointerEvents: 'none', zIndex: '9999' });
    document.body.appendChild(c);
    this.canvas = c;
    this.ctx = c.getContext('2d');
    this.resize();
    window.addEventListener('resize', this.resize);
  }

  resize() {
    if (!this.canvas) return;
    const dpr = window.devicePixelRatio || 1;
    this.canvas.width = Math.round(window.innerWidth * dpr);
    this.canvas.height = Math.round(window.innerHeight * dpr);
    this.canvas.style.width = window.innerWidth + 'px';
    this.canvas.style.height = window.innerHeight + 'px';
    this.ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  onCursorMove(cur) {
    if (this.props.onCursorMove) this.props.onCursorMove(cur);
    if (!this.div) return;
    if (this.props.isTermActive === false) return;
    if (this.props.boomOff) return;

    const now = performance.now();
    if (now - this.lastSpawn < 20) return;
    this.lastSpawn = now;

    const box = this.div.getBoundingClientRect();
    this.boom(box.left + cur.x + (cur.width || 8) / 2, box.top + cur.y + (cur.height || 16) / 2);
    if (this.props.boomShake) this.shake(now);
  }

  boom(x, y) {
    const colors = this.props.boomWow ? RAINBOW : GREEN;
    for (let i = howMany(); i > 0; i--) {
      const angle = Math.random() * Math.PI * 2;
      const speed = 1.5 + Math.random() * 3.5;
      this.sparks.push({
        x, y,
        vx: Math.cos(angle) * speed,
        vy: Math.sin(angle) * speed - 2,
        size: 2 + Math.random() * 3,
        alpha: 1,
        rgb: rgb(colors[Math.floor(Math.random() * colors.length)]),
      });
    }
    if (this.sparks.length > MAX) this.sparks.splice(0, this.sparks.length - MAX);
    if (!this.running) {
      this.running = true;
      requestAnimationFrame(this.draw);
    }
  }

  shake(now) {
    if (now - this.lastShake < 90 || !this.div) return;
    this.lastShake = now;
    const k = 2 + Math.random() * 3;
    const dx = Math.random() < 0.5 ? -k : k;
    const dy = Math.random() < 0.5 ? -k : k;
    this.div.style.transform = `translate3d(${dx}px, ${dy}px, 0)`;
    setTimeout(() => { if (this.div) this.div.style.transform = ''; }, 70);
  }

  draw() {
    const ctx = this.ctx;
    ctx.clearRect(0, 0, window.innerWidth, window.innerHeight);
    ctx.globalCompositeOperation = 'lighter';
    for (const s of this.sparks) {
      s.vy += GRAVITY;
      s.x += s.vx;
      s.y += s.vy;
      s.vx *= 0.985;
      s.alpha *= FADE;
      ctx.fillStyle = `rgba(${s.rgb[0]},${s.rgb[1]},${s.rgb[2]},${s.alpha})`;
      ctx.fillRect(s.x - s.size / 2, s.y - s.size / 2, s.size, s.size);
    }
    this.sparks = this.sparks.filter((s) => s.alpha > 0.06);
    if (this.sparks.length) {
      requestAnimationFrame(this.draw);
    } else {
      this.running = false;
      ctx.clearRect(0, 0, window.innerWidth, window.innerHeight);
    }
  }

  componentDidUpdate(prev) {
    if (prev.boomWow !== this.props.boomWow) notify(this.props.boomWow ? 'wow: rainbow' : 'wow: green');
    if (prev.boomShake !== this.props.boomShake) notify(this.props.boomShake ? 'shake: on' : 'shake: off');
    if (prev.boomOff !== this.props.boomOff) notify(this.props.boomOff ? 'boom: off' : 'boom: on');
  }

  componentWillUnmount() {
    window.removeEventListener('resize', this.resize);
    if (this.canvas) this.canvas.remove();
    this.canvas = null;
  }

  render() {
    return React.createElement(Term, Object.assign({}, this.props, {
      onDecorated: this.onDecorated,
      onCursorMove: this.onCursorMove,
    }));
  }
};
