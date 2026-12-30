(function () {
  'use strict';
  var NS = 'http://www.w3.org/2000/svg';
  var svg = document.getElementById('draw');
  var ink = document.getElementById('ink');
  var titleEl = document.getElementById('page-title');
  var promptEl = document.getElementById('prompt');
  var bubblesEl = document.getElementById('bubbles');
  var reportEl = document.getElementById('report');
  var reportText = document.getElementById('report-text');
  var choicesEl = document.getElementById('choices');
  var doneBtn = document.getElementById('done');
  var undoBtn = document.getElementById('undo');
  var stampBtn = document.getElementById('tool-stamp');

  var STAMP_PATH = [
    'M 0 -84 a 14 14 1 1 0 0.1 0',
    'M 0 -56 L 2 -20',
    'M -22 -44 Q 0 -52 24 -42',
    'M 2 -20 L -16 14',
    'M 2 -20 L 20 12',
    'M -6 -74 h 0.1',
    'M 7 -74 h 0.1',
    'M -7 -64 Q 0 -58 8 -65'
  ].join(' ');

  var state = { beat: 0, strokes: [], beatStart: 0, flags: {}, choices: {} };
  var tool = 'pen';
  var color = '#2b2b2b';
  var drawing = null;
  var basePrompt = '';
  var typing = null;

  var beats = [
    {
      title: 'MY PICTURE BOOK',
      report: "They say every story needs a beginning. Mine begins with a blank page and a box of crayons. I am going to tell you about my life in pictures. It is easier this way. If I draw it, I do not have to explain it.",
      prompt: 'Draw something. Anything.',
      need: { type: 'path', count: 1 },
      doneLabel: 'DONE DRAWING'
    },
    {
      report: "There. Now it is real. You cannot un-draw a thing once it is on the page.",
      afterType: function () {
        addStamp(0.74, 0.42);
        say('Hello! I am Mary. You gave me a face, so now I have one.', 0.74, 0.34);
      },
      choices: [
        { text: 'Nice to meet you, Mary.', flag: 'kind', reply: 'Mary smiles with the mouth you gave her. "Kind words make good crayon," she says.' },
        { text: 'Do I know you?', flag: 'wary', reply: '"You will," says Mary. "That is how it works with the people you draw."' }
      ],
      doneLabel: 'TURN THE PAGE'
    },
    {
      title: 'WHY THERES ONLY 3 WISE MEN',
      report: "Mary says a family should have more than one kind of smart. I do not know what she means, but I like the sound of it. So I write the question at the top of the page, like she wrote it, and I leave it there.",
      prompt: 'Draw 3 wise men. Use the FIGURE stamp.',
      need: { type: 'stamp', count: 3 },
      onProgress: function (n) {
        if (n >= 3 && !this._said) {
          this._said = true;
          say('LOOK, MARY! WISE MEN!', 0.5, 0.24);
        }
      },
      doneLabel: 'THAT IS ALL'
    },
    {
      report: "Some days I draw the same page twice. The second time my hands are shakier. Mary does not mind. She says a picture is a promise you can hold, and I think about that for a while.",
      prompt: 'Draw Mary again. One more figure.',
      need: { type: 'stamp', count: 1 },
      choices: [
        { text: 'Give her a crown.', flag: 'crown', reply: 'You draw a crooked crown. Mary wears it like it is the heaviest, best thing in the world.' },
        { text: 'Give her a flower.', flag: 'flower', reply: 'You draw a lopsided flower. Mary holds it like it is the heaviest, best thing in the world.' }
      ],
      doneLabel: 'TURN THE PAGE'
    },
    {
      title: 'THE LAST PAGE (SO FAR)',
      report: "This is where my report ends. I do not know what happens after the last page. But as long as someone is holding the crayon, the figures stay where I put them.",
      prompt: 'Draw the last page. Make it whatever you want it to be.',
      doneLabel: 'THE END',
      onDone: function () {
        var closing =
          (state.flags.kind
            ? 'Mary keeps the first kind thing anyone said to her. '
            : 'Mary does not hold the question against me. ') +
          (state.flags.crown
            ? 'She wears the crooked crown like a promise. '
            : 'She holds the lopsided flower like a promise. ') +
          'I keep the page. That is the whole report.';
        typeReport(closing, showTheEnd);
      }
    }
  ];

  function toPath(points) {
    if (points.length < 2) {
      return 'M ' + points[0][0] + ' ' + points[0][1] + ' l 0.1 0';
    }
    var d = 'M ' + points[0][0] + ' ' + points[0][1];
    for (var i = 1; i < points.length - 1; i++) {
      var x = points[i][0], y = points[i][1];
      var nx = points[i + 1][0], ny = points[i + 1][1];
      d += ' Q ' + x + ' ' + y + ' ' + (x + nx) / 2 + ' ' + (y + ny) / 2;
    }
    var last = points[points.length - 1];
    d += ' L ' + last[0] + ' ' + last[1];
    return d;
  }

  function renderStroke(s) {
    if (s.type === 'path') {
      var p = document.createElementNS(NS, 'path');
      p.setAttribute('d', toPath(s.points));
      p.setAttribute('stroke', s.color);
      p.setAttribute('fill', 'none');
      p.setAttribute('stroke-width', '3.2');
      p.setAttribute('stroke-linecap', 'round');
      return p;
    }
    var g = document.createElementNS(NS, 'g');
    g.setAttribute('transform', 'translate(' + s.x + ' ' + s.y + ') rotate(' + s.rot + ') scale(' + s.scale + ')');
    var sp = document.createElementNS(NS, 'path');
    sp.setAttribute('d', STAMP_PATH);
    sp.setAttribute('stroke', '#2b2b2b');
    sp.setAttribute('fill', 'none');
    sp.setAttribute('stroke-width', '2.6');
    sp.setAttribute('stroke-linecap', 'round');
    g.appendChild(sp);
    return g;
  }

  function renderAll() {
    ink.innerHTML = '';
    state.strokes.forEach(function (s) { ink.appendChild(renderStroke(s)); });
  }

  function toSvg(evt) {
    var p = svg.createSVGPoint();
    p.x = evt.clientX;
    p.y = evt.clientY;
    var m = svg.getScreenCTM();
    if (!m) return null;
    var q = p.matrixTransform(m.inverse());
    if (q.x < 0 || q.x > 1000 || q.y < 0 || q.y > 560) return null;
    return q;
  }

  function addStamp(fx, fy) {
    var s = {
      type: 'stamp',
      x: fx * 1000,
      y: fy * 560,
      rot: Math.random() * 14 - 7,
      scale: 0.85 + Math.random() * 0.3
    };
    state.strokes.push(s);
    ink.appendChild(renderStroke(s));
    updatePrompt();
    return s;
  }

  function say(text, fx, fy) {
    var b = document.createElement('div');
    b.className = 'bubble';
    b.textContent = text;
    b.style.left = fx * 100 + '%';
    b.style.top = fy * 100 + '%';
    bubblesEl.appendChild(b);
  }

  function typeReport(text, after) {
    clearInterval(typing);
    typing = null;
    choicesEl.innerHTML = '';
    reportText.textContent = '';
    var i = 0;
    typing = setInterval(function () {
      i++;
      reportText.textContent = text.slice(0, i);
      if (i >= text.length) {
        clearInterval(typing);
        typing = null;
        if (after) after();
      }
    }, 16);
    typing._skip = function () {
      clearInterval(typing);
      typing = null;
      reportText.textContent = text;
      if (after) after();
    };
  }

  reportEl.addEventListener('click', function () {
    if (typing && typing._skip) typing._skip();
  });

  function showChoices(choices, beatIdx) {
    choicesEl.innerHTML = '';
    choices.forEach(function (c) {
      var b = document.createElement('button');
      b.className = 'choice';
      b.textContent = c.text;
      b.onclick = function (e) {
        e.stopPropagation();
        state.flags[c.flag] = true;
        state.choices[beatIdx] = true;
        typeReport(c.reply);
      };
      choicesEl.appendChild(b);
    });
  }

  function currentCount() {
    var b = beats[state.beat];
    if (!b.need) return 0;
    var n = 0;
    for (var i = state.beatStart; i < state.strokes.length; i++) {
      if (state.strokes[i].type === b.need.type) n++;
    }
    return n;
  }

  function updatePrompt() {
    var b = beats[state.beat];
    promptEl.classList.remove('done');
    if (!b.need || !basePrompt) {
      promptEl.textContent = basePrompt || '';
      return;
    }
    var n = currentCount();
    var c = b.need.count;
    if (n >= c) {
      promptEl.textContent = basePrompt;
      promptEl.classList.add('done');
    } else {
      promptEl.textContent = basePrompt + ' (' + n + '/' + c + ')';
    }
    if (b.onProgress) b.onProgress(n);
  }

  function nudge(text) {
    promptEl.textContent = text;
    setTimeout(updatePrompt, 1600);
  }

  function flash(el) {
    el.classList.remove('flash');
    void el.offsetWidth;
    el.classList.add('flash');
  }

  function enterBeat(i) {
    state.beat = i;
    state.beatStart = state.strokes.length;
    var b = beats[i];
    titleEl.textContent = b.title || '';
    basePrompt = b.prompt || '';
    updatePrompt();
    doneBtn.textContent = b.doneLabel || 'FINISH PAGE';
    typeReport(b.report, function () {
      if (b.afterType) b.afterType();
      if (b.choices) showChoices(b.choices, i);
    });
  }

  function showTheEnd() {
    var ov = document.createElement('div');
    ov.id = 'theend';
    var span = document.createElement('span');
    span.textContent = 'THE END';
    ov.appendChild(span);
    var again = document.createElement('button');
    again.className = 'tool-btn';
    again.textContent = 'read it again';
    again.onclick = function () { location.reload(); };
    ov.appendChild(again);
    document.getElementById('stage').appendChild(ov);
  }

  svg.addEventListener('pointerdown', function (e) {
    var pt = toSvg(e);
    if (!pt) return;
    if (tool === 'stamp') {
      addStamp(pt.x / 1000, pt.y / 560);
      return;
    }
    svg.setPointerCapture(e.pointerId);
    drawing = { type: 'path', color: color, points: [[pt.x, pt.y]] };
    drawing.el = renderStroke(drawing);
    ink.appendChild(drawing.el);
  });

  svg.addEventListener('pointermove', function (e) {
    if (!drawing) return;
    var pt = toSvg(e);
    if (!pt) return;
    var last = drawing.points[drawing.points.length - 1];
    if (Math.hypot(pt.x - last[0], pt.y - last[1]) < 3) return;
    drawing.points.push([pt.x, pt.y]);
    drawing.el.setAttribute('d', toPath(drawing.points));
  });

  window.addEventListener('pointerup', function () {
    if (!drawing) return;
    state.strokes.push(drawing);
    drawing = null;
    updatePrompt();
  });

  document.querySelectorAll('.crayon').forEach(function (c) {
    c.onclick = function () {
      color = c.dataset.color;
      tool = 'pen';
      document.querySelectorAll('.crayon').forEach(function (x) {
        x.classList.toggle('selected', x === c);
      });
      stampBtn.classList.remove('active');
    };
  });

  stampBtn.onclick = function () {
    tool = tool === 'stamp' ? 'pen' : 'stamp';
    stampBtn.classList.toggle('active', tool === 'stamp');
  };

  undoBtn.onclick = function () {
    if (drawing) return;
    state.strokes.pop();
    renderAll();
    updatePrompt();
  };

  doneBtn.onclick = function () {
    var b = beats[state.beat];
    if (b.choices && !state.choices[state.beat]) {
      flash(doneBtn);
      nudge('Pick an answer first.');
      return;
    }
    if (b.need && currentCount() < b.need.count) {
      flash(doneBtn);
      nudge(basePrompt);
      return;
    }
    if (b.onDone) {
      b.onDone();
      return;
    }
    enterBeat(state.beat + 1);
  };

  enterBeat(0);
})();
