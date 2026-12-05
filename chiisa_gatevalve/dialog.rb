# encoding: UTF-8
# Panel HtmlDialog: pilih DN, lihat dimensi katalog, buat komponen.

require 'json'

module Chiisa
  module GateValve
    module Dialog
      module_function

      def data_json
        rows = SIZES.keys.sort.map do |dn|
          p = SIZES[dn]
          d = Builder.build(dn)
          {
            'dn' => dn, 'l' => p[:l], 'd1' => p[:d1], 'c' => p[:c],
            'd' => p[:d], 't' => p[:t], 'f' => p[:f], 'n' => p[:n],
            'hl' => p[:hl], 'd0' => p[:d0], 'h' => p[:h],
            'mass' => d[:mass].round(2), 'face' => d[:polys].length
          }
        end
        JSON.generate(rows)
      end

      def html
        <<HTML
<!DOCTYPE html>
<html><head><meta charset="utf-8">
<style>
  html,body { margin:0; padding:0; }
  body { font-family:"Segoe UI",Arial,sans-serif; font-size:12px;
         background:#f6f6f3; color:#222; padding:10px; }
  h1 { font-size:13px; margin:0 0 2px 0; font-weight:600; }
  .sub { color:#666; font-size:11px; margin-bottom:8px; }
  label { display:block; color:#666; font-size:10.5px; margin-top:8px; }
  select { width:100%; padding:5px; font-size:12px; }
  table { border-collapse:collapse; width:100%; margin-top:8px; }
  td { padding:3px 2px; border-bottom:1px solid #e4e4df; font-size:11.5px; }
  td.k { color:#666; width:56%; }
  td.v { text-align:right; font-variant-numeric:tabular-nums; }
  button { width:100%; padding:8px; font-size:12px; margin-top:9px;
           border-radius:4px; cursor:pointer; }
  #gen { background:#2f6f9f; color:#fff; border:1px solid #2a628d; }
  #close { background:#e9e9e5; border:1px solid #cfcfc9; }
  #status { margin-top:8px; font-size:11px; color:#444; min-height:30px;
            background:#fff; border:1px solid #e4e4df; border-radius:3px;
            padding:5px; }
  #status.err { color:#a33; }
  .note { color:#777; font-size:10.5px; margin-top:6px; }
  .warn { color:#a33; }
</style></head>
<body>
<h1>Gate Valve</h1>
<div class="sub">KITZ Fig. FG16F &middot; PN16 rising stem</div>
<label>Ukuran</label>
<select id="dn"></select>
<table id="tab"></table>
<button id="gen">Buat Gate Valve</button>
<button id="close">Tutup</button>
<div id="status"></div>
<div class="note">Dimensi dari katalog. Massa perkiraan (katalog tidak
memberi berat). Profil bodi &amp; bonnet aproksimasi.</div>
<script>
var DATA = #{data_json};
var elDn = document.getElementById('dn');
var elTab = document.getElementById('tab');

DATA.forEach(function (r) {
  var o = document.createElement('option');
  o.value = r.dn;
  o.textContent = 'DN' + r.dn;
  elDn.appendChild(o);
});
elDn.value = '100';

function row() {
  for (var i = 0; i < DATA.length; i++) {
    if (DATA[i].dn === parseInt(elDn.value, 10)) { return DATA[i]; }
  }
  return null;
}

function setRows(rows) {
  elTab.innerHTML = '';
  rows.forEach(function (r) {
    var tr = document.createElement('tr');
    var a = document.createElement('td');
    a.className = 'k';
    a.textContent = r[0];
    var b = document.createElement('td');
    b.className = 'v' + (r[2] ? ' warn' : '');
    b.textContent = r[1];
    tr.appendChild(a);
    tr.appendChild(b);
    elTab.appendChild(tr);
  });
}

function show() {
  var r = row();
  if (!r) { return; }
  setRows([
    ['Bore (DN)', r.dn + ' mm'],
    ['Face-to-face (L)', r.l + ' mm'],
    ['Flange OD (D1)', r.d1 + ' mm'],
    ['Bolt circle (C)', r.c + ' mm'],
    ['Muka gasket (D)', r.d + ' mm'],
    ['Tebal flange (t)', r.t + ' mm'],
    ['Baut', r.n + ' x \\u00f8' + r.hl + ' mm'],
    ['Handwheel (D0)', r.d0 + ' mm'],
    ['Tinggi total (H)', r.h + ' mm'],
    ['Berat', r.mass.toFixed(1) + ' kg (perkiraan)', true]
  ]);
  setStatus('Pilih ukuran, lalu klik Buat Gate Valve.', true);
}

function setStatus(msg, ok) {
  var s = document.getElementById('status');
  s.textContent = msg;
  s.className = ok ? '' : 'err';
}

elDn.onchange = show;
show();

document.getElementById('gen').onclick = function () {
  setStatus('Membuat DN' + elDn.value + '...', true);
  sketchup.gatevalve_generate(parseInt(elDn.value, 10));
};
document.getElementById('close').onclick = function () {
  sketchup.gatevalve_close();
};
</script>
</body></html>
HTML
      end

      def show
        if @dialog && @dialog.visible?
          @dialog.bring_to_front
          return @dialog
        end
        @dialog = UI::HtmlDialog.new(
          :dialog_title => 'Chiisa Gate Valve',
          :preferences_key => 'chiisa_gatevalve_dialog',
          :scrollable => false,
          :resizable => false,
          :width => 330,
          :height => 520,
          :style => UI::HtmlDialog::STYLE_DIALOG
        )
        @dialog.set_html(html)
        @dialog.add_action_callback('gatevalve_generate') do |_ctx, dn|
          begin
            res = Chiisa::GateValve.generate(dn.to_i)
            @dialog.execute_script("setStatus(#{res[:message].inspect}, true);")
          rescue StandardError => e
            puts "Chiisa Gate Valve: #{e.class}: #{e.message}"
            @dialog.execute_script(
              "setStatus(#{('Gagal: ' + e.message).inspect}, false);"
            )
          end
        end
        @dialog.add_action_callback('gatevalve_close') do |_ctx|
          @dialog.close
        end
        @dialog.show
        @dialog
      end
    end
  end
end
