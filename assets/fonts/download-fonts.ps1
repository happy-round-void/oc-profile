# Atelier — 번들 폰트 다운로더
# 한글 30종 + 영문 30종의 woff2를 self-host용으로 내려받고 fonts.css를 생성한다.
# 소스: fontsource(@jsDelivr) 단일 korean/latin subset woff2, Pretendard는 orioncactus npm.
# 실행:  powershell -ExecutionPolicy Bypass -File .\download-fonts.ps1

$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root  = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
$files = Join-Path $root 'files'
New-Item -ItemType Directory -Force -Path $files | Out-Null

# 표준 unicode-range (subset 파일이 각 범위 글리프만 담으므로 넉넉히 잡아도 안전)
$LAT = 'U+0000-00FF,U+0131,U+0152-0153,U+2000-206F,U+20A0-20BF,U+2122,U+2212,U+FEFF,U+FFFD'
$KOR = 'U+1100-11FF,U+3000-303F,U+3130-318F,U+3200-32FF,U+A960-A97F,U+AC00-D7A3,U+FF00-FFEF'

# n=CSS family, slug=fontsource pkg, w=weights, s=subsets, src(옵션)=pretendard, cat=분류
$manifest = @(
 @{ n='Pretendard';       slug='pretendard';       w=@(400,700);     s=@('all');            src='pretendard'; cat='ko-sans' },
 @{ n='Noto Sans KR';     slug='noto-sans-kr';     w=@(400,700);     s=@('latin','korean'); cat='ko-sans' },
 @{ n='Gothic A1';        slug='gothic-a1';        w=@(400,700);     s=@('latin','korean'); cat='ko-sans' },
 @{ n='IBM Plex Sans KR'; slug='ibm-plex-sans-kr'; w=@(400,600);     s=@('latin','korean'); cat='ko-sans' },
 @{ n='Nanum Gothic';     slug='nanum-gothic';     w=@(400,800);     s=@('latin','korean'); cat='ko-sans' },
 @{ n='Gowun Dodum';      slug='gowun-dodum';      w=@(400);         s=@('latin','korean'); cat='ko-sans' },
 @{ n='Nanum Myeongjo';   slug='nanum-myeongjo';   w=@(400,800);     s=@('latin','korean'); cat='ko-serif' },
 @{ n='Gowun Batang';     slug='gowun-batang';     w=@(400,700);     s=@('latin','korean'); cat='ko-serif' },
 @{ n='Song Myung';       slug='song-myung';       w=@(400);         s=@('latin','korean'); cat='ko-serif' },
 @{ n='Hahmlet';          slug='hahmlet';          w=@(400,700);     s=@('latin','korean'); cat='ko-serif' },
 @{ n='Black Han Sans';   slug='black-han-sans';   w=@(400);         s=@('latin','korean'); cat='ko-display' },
 @{ n='Do Hyeon';         slug='do-hyeon';         w=@(400);         s=@('latin','korean'); cat='ko-display' },
 @{ n='Jua';              slug='jua';              w=@(400);         s=@('latin','korean'); cat='ko-display' },
 @{ n='Gugi';             slug='gugi';             w=@(400);         s=@('latin','korean'); cat='ko-display' },
 @{ n='Gaegu';            slug='gaegu';            w=@(400,700);     s=@('latin','korean'); cat='ko-hand' },
 @{ n='Nanum Pen Script'; slug='nanum-pen-script'; w=@(400);         s=@('latin','korean'); cat='ko-hand' },
 @{ n='Gamja Flower';     slug='gamja-flower';     w=@(400);         s=@('latin','korean'); cat='ko-hand' },
 @{ n='Archivo';          slug='archivo';          w=@(400,700,900); s=@('latin');          cat='en-sans' },
 @{ n='Space Grotesk';    slug='space-grotesk';    w=@(400,700);     s=@('latin');          cat='en-sans' },
 @{ n='Anton';            slug='anton';            w=@(400);         s=@('latin');          cat='en-display' },
 @{ n='Bebas Neue';       slug='bebas-neue';       w=@(400);         s=@('latin');          cat='en-display' },
 @{ n='Syne';             slug='syne';             w=@(700,800);     s=@('latin');          cat='en-display' },
 @{ n='Unbounded';        slug='unbounded';        w=@(700);         s=@('latin');          cat='en-display' },
 @{ n='Fraunces';         slug='fraunces';         w=@(400,600);     s=@('latin');          cat='en-serif' },
 @{ n='Newsreader';       slug='newsreader';       w=@(400);         s=@('latin');          cat='en-serif' },
 @{ n='Instrument Serif'; slug='instrument-serif'; w=@(400);         s=@('latin');          cat='en-serif' },
 @{ n='Pirata One';       slug='pirata-one';       w=@(400);         s=@('latin');          cat='en-black' },
 @{ n='Space Mono';       slug='space-mono';       w=@(400,700);     s=@('latin');          cat='en-mono' },
 @{ n='IBM Plex Mono';    slug='ibm-plex-mono';    w=@(400,700);     s=@('latin');          cat='en-mono' },
 @{ n='Sunflower';            slug='sunflower';            w=@(500);     s=@('latin','korean'); cat='ko-sans' },
 @{ n='Dongle';               slug='dongle';               w=@(400,700); s=@('latin','korean'); cat='ko-sans' },
 @{ n='Stylish';              slug='stylish';              w=@(400);     s=@('latin','korean'); cat='ko-sans' },
 @{ n='Nanum Gothic Coding';  slug='nanum-gothic-coding';  w=@(400,700); s=@('latin','korean'); cat='ko-sans' },
 @{ n='Gasoek One';           slug='gasoek-one';           w=@(400);     s=@('latin','korean'); cat='ko-display' },
 @{ n='Kirang Haerang';       slug='kirang-haerang';       w=@(400);     s=@('latin','korean'); cat='ko-display' },
 @{ n='Yeon Sung';            slug='yeon-sung';            w=@(400);     s=@('latin','korean'); cat='ko-display' },
 @{ n='Cute Font';            slug='cute-font';            w=@(400);     s=@('latin','korean'); cat='ko-display' },
 @{ n='Poor Story';           slug='poor-story';           w=@(400);     s=@('latin','korean'); cat='ko-hand' },
 @{ n='Hi Melody';            slug='hi-melody';            w=@(400);     s=@('latin','korean'); cat='ko-hand' },
 @{ n='Dokdo';                slug='dokdo';                w=@(400);     s=@('latin','korean'); cat='ko-hand' },
 @{ n='Nanum Brush Script';   slug='nanum-brush-script';   w=@(400);     s=@('latin','korean'); cat='ko-hand' },
 @{ n='Single Day';           slug='single-day';           w=@(400);     s=@('korean');         cat='ko-hand' },
 @{ n='Inter';                slug='inter';                w=@(400,700); s=@('latin');          cat='en-sans' },
 @{ n='Manrope';              slug='manrope';              w=@(400,700); s=@('latin');          cat='en-sans' },
 @{ n='Work Sans';            slug='work-sans';            w=@(400,700); s=@('latin');          cat='en-sans' },
 @{ n='DM Sans';              slug='dm-sans';              w=@(400,700); s=@('latin');          cat='en-sans' },
 @{ n='Sora';                 slug='sora';                 w=@(400,700); s=@('latin');          cat='en-sans' },
 @{ n='Oswald';               slug='oswald';               w=@(400,700); s=@('latin');          cat='en-display' },
 @{ n='Archivo Black';        slug='archivo-black';        w=@(400);     s=@('latin');          cat='en-display' },
 @{ n='Big Shoulders Display';slug='big-shoulders-display';w=@(400,700); s=@('latin');          cat='en-display' },
 @{ n='Bricolage Grotesque';  slug='bricolage-grotesque';  w=@(400,700); s=@('latin');          cat='en-display' },
 @{ n='Abril Fatface';        slug='abril-fatface';        w=@(400);     s=@('latin');          cat='en-display' },
 @{ n='Playfair Display';     slug='playfair-display';     w=@(400,700); s=@('latin');          cat='en-serif' },
 @{ n='DM Serif Display';     slug='dm-serif-display';     w=@(400);     s=@('latin');          cat='en-serif' },
 @{ n='Libre Baskerville';    slug='libre-baskerville';    w=@(400,700); s=@('latin');          cat='en-serif' },
 @{ n='Cormorant Garamond';   slug='cormorant-garamond';   w=@(400,600); s=@('latin');          cat='en-serif' },
 @{ n='Spectral';             slug='spectral';             w=@(400,700); s=@('latin');          cat='en-serif' },
 @{ n='EB Garamond';          slug='eb-garamond';          w=@(400,700); s=@('latin');          cat='en-serif' },
 @{ n='JetBrains Mono';       slug='jetbrains-mono';       w=@(400,700); s=@('latin');          cat='en-mono' },
 @{ n='DM Mono';              slug='dm-mono';              w=@(400,500); s=@('latin');          cat='en-mono' }
)

$ok=0; $fail=0; $prNames=@{400='Regular';700='Bold'}
foreach($f in $manifest){
  foreach($w in $f.w){
    foreach($s in $f.s){
      if($f.src -eq 'pretendard'){
        $url = "https://cdn.jsdelivr.net/npm/pretendard@1.3.9/dist/web/static/woff2/Pretendard-$($prNames[$w]).woff2"
      } else {
        $url = "https://cdn.jsdelivr.net/npm/@fontsource/$($f.slug)@5/files/$($f.slug)-$s-$w-normal.woff2"
      }
      $out = Join-Path $files ("{0}-{1}-{2}.woff2" -f $f.slug,$w,$s)
      try {
        Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing -TimeoutSec 60
        $kb=[int]((Get-Item $out).Length/1KB); $ok++; "OK   {0,5}KB  {1}" -f $kb,(Split-Path $out -Leaf)
      } catch { $fail++; "FAIL         {0}" -f (Split-Path $out -Leaf); if(Test-Path $out){Remove-Item $out -Force} }
    }
  }
}

# fonts.css 생성 (실제로 받아진 파일만)
$css = New-Object System.Collections.Generic.List[string]
$css.Add('/* Atelier bundled fonts — self-hosted woff2. Generated by download-fonts.ps1 */')
foreach($f in $manifest){
  foreach($w in $f.w){
    foreach($s in $f.s){
      $file = "{0}-{1}-{2}.woff2" -f $f.slug,$w,$s
      if(Test-Path (Join-Path $files $file)){
        $range = ''
        if($s -eq 'latin'){ $range = "`n  unicode-range: $LAT;" }
        elseif($s -eq 'korean'){ $range = "`n  unicode-range: $KOR;" }
        $css.Add("@font-face {`n  font-family: '$($f.n)';`n  font-style: normal;`n  font-weight: $w;`n  font-display: swap;`n  src: url('./files/$file') format('woff2');$range`n}")
      }
    }
  }
}
Set-Content -Path (Join-Path $root 'fonts.css') -Value ($css -join "`n`n") -Encoding utf8
"`n== downloaded $ok, failed $fail  ->  fonts.css written =="
