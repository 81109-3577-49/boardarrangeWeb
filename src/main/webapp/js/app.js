    function downloadText() {
      const text = document.getElementById("hiddenText2").textContent;

      const blob = new Blob([text], { type: "text/plain" });
      const link = document.createElement("a");
      link.href = URL.createObjectURL(blob);
      link.download = "werewolf-input.txt";
      link.click();
      URL.revokeObjectURL(link.href);
    }
    
    function downloadSampleText() { //sampleinput
    	const text = document.getElementById("sampleinput").textContent;
        const blob = new Blob([text], { type: "text/plain" });
        const link = document.createElement("a");
        link.href = URL.createObjectURL(blob);
        link.download = "werewolf-sample-input.txt";
        link.click();
        URL.revokeObjectURL(link.href);
    }
    
    function loadSample() {
    	const text = document.getElementById("sampleinput").textContent;
    	document.getElementById("hiddenText").value = text;
    	const form = document.getElementById("myForm");
    	const hidden = document.createElement("input");
    	hidden.type = "hidden";
    	hidden.name = "button";
    	hidden.value = "読み込み";
    	form.appendChild(hidden);
    	form.submit();
    }
    function loadSample0() {
    	const text = document.getElementById("sampleinput0").textContent;
    	document.getElementById("hiddenText").value = text;
    	const form = document.getElementById("myForm");
    	const hidden = document.createElement("input");
    	hidden.type = "hidden";
    	hidden.name = "button";
    	hidden.value = "読み込み";
    	form.appendChild(hidden);
    	form.submit();
    }
    
    document.getElementById("fileInput").addEventListener("change", function(event) {
        const file = event.target.files[0];
        if (!file) return;

        const reader = new FileReader();
        reader.onload = function(e) {
          const text = e.target.result;
          document.getElementById("hiddenText").value = text; 
        };
        reader.readAsText(file, "UTF-8");
      });
    
    function sendWithExtra() {
    	  const form = document.getElementById("myForm");

    	  // 追加で name="extra" を送る
    	  const hidden = document.createElement("input");
    	  hidden.type = "hidden";
    	  hidden.name = "button";
    	  hidden.value = "状態変更";

    	  form.appendChild(hidden);
    	  form.submit();
    }
(function() {
	var panels = document.querySelectorAll('.tab-panel');
	if (panels.length === 0) return;
	var items = document.querySelectorAll('.view-item');
	var vbtns = document.querySelectorAll('.view-btn[data-target]');
	var rows = document.querySelectorAll('.view-rows .view-select');

	var nav = document.createElement('div'); nav.className = 'tab-nav';
	var left = document.createElement('div'); left.className = 'nav-left';
	var right = document.createElement('div'); right.className = 'nav-right';
	nav.appendChild(left); nav.appendChild(right);
	for (var r = 0; r < rows.length; r++) { right.appendChild(rows[r]); }
	panels[0].parentNode.insertBefore(nav, panels[0]);

	function label(p) {
		var t = p.querySelector('.tab-title');
		return t ? t.textContent.replace(/\s+/g, ' ').trim() : '';
	}
	var buttons = [];
	var defIndex = 0;
	for (var i = 0; i < panels.length; i++) {
		if (label(panels[i]) === '全体') { defIndex = i; }
	}
	function hideAll() {
		for (var a = 0; a < panels.length; a++) { panels[a].style.display = 'none'; buttons[a].className = 'tab-btn'; }
		for (var b = 0; b < items.length; b++) { items[b].style.display = 'none'; }
		for (var c = 0; c < vbtns.length; c++) { vbtns[c].classList.remove('active'); }
	}
	function showPanel(i) {
		hideAll();
		panels[i].style.display = '';
		buttons[i].className = 'tab-btn active';
		try { sessionStorage.setItem('sel', 'tab:' + label(panels[i])); } catch (e) {}
	}
	function showView(btn) {
		hideAll();
		btn.classList.add('active');
		var t = document.getElementById(btn.getAttribute('data-target'));
		if (t) { t.style.display = ''; }
		try { sessionStorage.setItem('sel', 'view:' + btn.getAttribute('data-key')); } catch (e) {}
	}
	panels.forEach(function(p, i) {
		var b = document.createElement('button');
		b.type = 'button';
		b.className = 'tab-btn';
		b.innerHTML = p.querySelector('.tab-title').innerHTML;
		b.addEventListener('click', function() { showPanel(i); });
		left.appendChild(b);
		buttons.push(b);
	});
	for (var m = 0; m < vbtns.length; m++) {
		vbtns[m].addEventListener('click', function() {
			if (this.classList.contains('active')) { showPanel(defIndex); } else { showView(this); }
		});
	}

	var saved = null;
	try { saved = sessionStorage.getItem('sel'); } catch (e) {}
	var done = false;
	if (saved) {
		if (saved.indexOf('tab:') === 0) {
			for (var s = 0; s < panels.length; s++) {
				if ('tab:' + label(panels[s]) === saved) { showPanel(s); done = true; break; }
			}
		}
		else if (saved.indexOf('view:') === 0) {
			for (var v = 0; v < vbtns.length; v++) {
				if ('view:' + vbtns[v].getAttribute('data-key') === saved) { showView(vbtns[v]); done = true; break; }
			}
		}
	}
	if (!done) { showPanel(defIndex); }
})();
(function() {
	var inp = document.getElementById('pane-input');
	var res = document.getElementById('pane-result');
	if (!inp || !res) return;
	var bi = document.getElementById('main-btn-input');
	var br = document.getElementById('main-btn-result');
	if (!bi || !br) return;

	function show(w) {
		inp.style.display = (w === 'input') ? '' : 'none';
		res.style.display = (w === 'result') ? '' : 'none';
		bi.className = 'tab-btn main' + (w === 'input' ? ' active' : '');
		br.className = 'tab-btn main' + (w === 'result' ? ' active' : '');
		try { sessionStorage.setItem('mainTab', w); } catch (e) {}
	}
	bi.addEventListener('click', function() { show('input'); });
	br.addEventListener('click', function() { show('result'); });

	var run = document.querySelectorAll('input[name="button"][value="整理実行"]');
	for (var i = 0; i < run.length; i++) {
		run[i].addEventListener('click', function() {
			try { sessionStorage.setItem('mainTab', 'result'); } catch (e) {}
		});
	}

	var saved = null;
	try { saved = sessionStorage.getItem('mainTab'); } catch (e) {}
	var hasResult = res.querySelector('.tab-panel') !== null;
	show(saved === 'result' && hasResult ? 'result' : 'input');
})();
(function() {
	var ms = 13 * 60 * 1000;
	function ping() {
		if (document.hidden) return;
		fetch('ping.jsp', { cache: 'no-store' }).catch(function() {});
	}
	setInterval(ping, ms);
	document.addEventListener('visibilitychange', function() {
		if (!document.hidden) ping();
	});
})();