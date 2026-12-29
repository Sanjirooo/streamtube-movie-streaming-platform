<?php
// Pasang poster + banner asli dari TMDB. Cara: TMDB_KEY=keylu php docker/pasang-poster.php
require __DIR__ . "/../config/database.php";
$k = preg_replace("/\s+/", "", (string)getenv("TMDB_KEY"));
if ($k === "") exit("KEY KOSONG, jalanin: TMDB_KEY=keylu php docker/pasang-poster.php\n");
function tmdb($p) {
  global $k;
  $v4 = strlen($k) > 40;
  $c = stream_context_create(["http" => ["ignore_errors" => true, "timeout" => 20, "header" => $v4 ? "Authorization: Bearer $k" : "Accept: application/json"]]);
  $r = @file_get_contents("https://api.themoviedb.org/3/$p?language=en-US" . ($v4 ? "" : "&api_key=" . urlencode($k)), false, $c);
  if ($r === false) exit("KONEKSI KE TMDB GAGAL\n");
  return json_decode($r, true) ?: [];
}
$x = tmdb("configuration");
if (empty($x["images"])) exit("DITOLAK TMDB: " . ($x["status_message"] ?? "tidak ada pesan") . " (panjang key: " . strlen($k) . ")\n");
$m = [1=>"tv/63333",2=>"tv/66732",3=>"tv/119051",4=>"movie/438631",5=>"movie/414906",6=>"movie/634649",7=>"movie/155",8=>"movie/872585",9=>"movie/27205",10=>"movie/157336",11=>"movie/299534",12=>"movie/475557",13=>"tv/1396",14=>"tv/1399",15=>"tv/71912",16=>"tv/71446",17=>"tv/94997",18=>"tv/93405",19=>"tv/2316",20=>"tv/1668",21=>"movie/98",22=>"movie/76600"];
$ok = 0;
foreach ($m as $id => $p) {
  $row = querySingle("SELECT title FROM movies WHERE id=?", [$id]);
  $j = tmdb($p);
  if (!$row || empty($j["poster_path"]) || empty($j["backdrop_path"])) { echo "GAGAL $id " . ($row["title"] ?? "?") . "\n"; continue; }
  $t = $j["title"] ?? $j["name"];
  similar_text(strtolower($t), strtolower($row["title"]), $pct);
  if ($pct < 75) { echo "DILEWATI $id {$row["title"]} (TMDB: $t)\n"; continue; }
  $b = "https://image.tmdb.org/t/p/w1280" . $j["backdrop_path"];
  $r = execute("UPDATE movies SET poster=?, banner=? WHERE id=?", ["https://image.tmdb.org/t/p/w500" . $j["poster_path"], $b, $id]);
  execute("UPDATE hero_slides SET banner=? WHERE movie_id=?", [$b, $id]);
  if ($r["success"]) { $ok++; echo "OK $id $t\n"; }
}
echo "SELESAI $ok dari 22\n";
