"""Package paired, unmodified HTML and Flutter renders for offline review."""
from base64 import b64encode
from pathlib import Path
import json

def src(folder, key):
    data = (Path("build") / folder / (key+".png")).read_bytes()
    return "data:image/png;base64," + b64encode(data).decode("ascii")

names = {
    "s02":"Beranda siswa", "a01":"Pembuka", "a02":"Masuk", "s01a":"Pengenalan",
    "s03":"Ruang Cerita", "s05":"Percakapan", "s06":"Komunitas",
    "s15a":"Ruang Edukasi", "s16a":"Profil siswa", "p01":"Beranda Guru BK",
    "p02":"Daftar Konsultasi", "di01":"Beranda Dinas", "di02":"Laporan Guru",
    "di04":"Moderasi", "pa01":"Rumah REKAT"
}
pairs = [[label,src("reference",key),src("preview",key)] for key,label in names.items()]
Path("Perbandingan REKAT.html").write_text("""<!doctype html>
<html lang="id"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>REKAT · Perbandingan tampilan</title>
<style>
body{font:15px system-ui;margin:24px auto;padding:0 14px;max-width:800px;color:#153853;background:#f4f9fc}
header,main,nav{display:flex;align-items:center;justify-content:space-between;gap:12px}
header{flex-wrap:wrap}h1{font-size:22px;margin:0}
select,button{font:inherit;border:1px solid #cde2ff;background:white;color:inherit;border-radius:12px;padding:9px}
button{cursor:pointer}figure{margin:0;max-width:375px;min-width:0}img{display:block;width:100%;height:auto;border-radius:18px;box-shadow:0 6px 22px #15385312}
figcaption{font-weight:650;text-align:center;padding:12px}p{font-size:13px;color:#4e6071}
@media(max-width:560px){nav{gap:4px}select{max-width:210px}body{margin-top:12px}}
</style>
<header><h1>REKAT · v1.8</h1><nav><button aria-label="Sebelumnya" onclick="step(-1)">←</button><select aria-label="Pilih layar"></select><button aria-label="Berikutnya" onclick="step(1)">→</button></nav></header>
<main><figure><figcaption>HTML asli</figcaption><img alt="Prototipe HTML"></figure><figure><figcaption>Flutter</figcaption><img alt="Render widget Flutter"></figure></main>
<p>Ukuran acuan 375 × 780. Flutter menyesuaikan tinggi layar dan menambahkan panduan, akun uji, serta keterangan simulasi SOS. Hasil di HP bergantung pada area sistem dan ukuran teks.</p>
<script>
const pairs="""+json.dumps(pairs)+""";
const select=document.querySelector("select");
pairs.forEach(([name],i)=>select.add(new Option(name,i)));
function show(){document.querySelectorAll("img").forEach((img,i)=>img.src=pairs[select.selectedIndex][i+1])}
function step(n){select.selectedIndex=(select.selectedIndex+n+pairs.length)%pairs.length;show()}
select.onchange=show;show();
</script></html>""", encoding="utf-8")
