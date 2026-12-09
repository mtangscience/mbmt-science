# Builds the class website (AP Biology + Chemistry) for Vercel from the working copies in Claude Projects.
# Run it again whenever a simulation, practice page or the Study Hub changes:
#   powershell -ExecutionPolicy Bypass -File build-site.ps1
# Output: the "site" folder next to this script. Never edit "site" by hand; edit the originals and rebuild.
# To add something new: add one line to $pages (a page) and one line to $courses (its card), then rebuild.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here                       # ...\Claude Projects
$site = Join-Path $here 'site'
$utf8 = New-Object System.Text.UTF8Encoding($false)    # UTF-8 without a byte-order mark

# ---------------------------------------------------------------------------------------------------------
# 1. PAGES: the working copy of each page (relative to Claude Projects), where it goes on the site, and which
#    course / section it belongs to (used for the top bar). AP Biology simulation addresses match the old
#    class Google Site, so old links translate one-for-one.
# ---------------------------------------------------------------------------------------------------------
$pages = @(
  # AP Biology
  @{ src='AP Biology\Simulations\AP Bio Simulations\ap-bio-simulations.html';                 out='ap-biology\simulations\index.html';                      course='ap'; section='sims' },
  @{ src='AP Biology\Study Hub\index_3.html';                                                 out='ap-biology\study-hub\index.html';                        course='ap'; section='study'; width='860px' },
  @{ src='AP Biology\Simulations\Protein Structure Lab\protein-structure-lab.html';            out='ap-biology\simulations\protein-structure\index.html';    course='ap'; section='sims' },
  @{ src='AP Biology\Simulations\Membrane Transport Lab\membrane-transport-lab.html';          out='ap-biology\simulations\membrane-transport\index.html';   course='ap'; section='sims' },
  @{ src='AP Biology\Simulations\Tonicity Lab\tonicity-lab.html';                              out='ap-biology\simulations\tonicity\index.html';             course='ap'; section='sims' },
  @{ src='AP Biology\Simulations\ETC Simulation\etc-simulation.html';                          out='ap-biology\simulations\electron-transport-chain\index.html'; course='ap'; section='sims' },
  @{ src='AP Biology\Simulations\Cell Communication Lab\cell-communication-lab.html';          out='ap-biology\simulations\cell-communication\index.html';   course='ap'; section='sims' },
  @{ src='AP Biology\Simulations\Cell Cycle Regulators Lab\cell-cycle-regulators-lab.html';    out='ap-biology\simulations\cell-cycle-mitosis\index.html';   course='ap'; section='sims' },
  @{ src='AP Biology\Simulations\Feedback Loops Lab\feedback-loops-lab.html';                  out='ap-biology\simulations\feedback\index.html';             course='ap'; section='sims' },
  # Chemistry
  @{ src='Chemistry\Simulations\Lewis Structure Lab\Lewis Structure Lab.html';                 out='chemistry\simulations\lewis-structure\index.html';       course='chem'; section='sims' },
  @{ src='Chemistry\Simulations\Periodic Table Explorer\periodic-table-explorer.html';         out='chemistry\simulations\periodic-table-explorer\index.html'; course='chem'; section='sims' },
  @{ src='Chemistry\Assessments\Unit Practice\unit-1-practice.html';                           out='chemistry\practice\unit-1-energy-matter\index.html';     course='chem'; section='practice' },
  @{ src='Chemistry\Assessments\Unit Practice\unit-2-practice.html';                           out='chemistry\practice\unit-2-heat-earth-system\index.html'; course='chem'; section='practice' },
  @{ src='Chemistry\Assessments\Unit Practice\unit-3-practice.html';                           out='chemistry\practice\unit-3-atoms-elements\index.html';    course='chem'; section='practice' },
  @{ src='Chemistry\Assessments\Unit Practice\bonding-practice.html';                          out='chemistry\practice\unit-4-molecules-compounds\index.html'; course='chem'; section='practice' },
  @{ src='Chemistry\Assessments\Unit Practice\periodic-trends-poe.html';                       out='chemistry\practice\periodic-trends\index.html';          course='chem'; section='practice' }
)

# Files copied as they are (no page changes). The review-station ANSWER KEY is deliberately left out: it is
# teacher-only and everything on this site is public.
$files = @(
  @{ src='AP Biology\Assessments\Unit 1-4 Review Stations\unit-1-4-review-student-handout.pdf'; out='ap-biology\review\unit-1-4-review-student-handout.pdf' },
  @{ src='AP Biology\Assessments\Unit 1-4 Review Stations\unit-1-4-review-station-cards.pdf';    out='ap-biology\review\unit-1-4-review-station-cards.pdf' }
)

# ---------------------------------------------------------------------------------------------------------
# 2. COURSE PAGES: what appears on /ap-biology and /chemistry. Each section is a grid of cards.
#    card = unit label, title, one-sentence description, address, optional tags.
# ---------------------------------------------------------------------------------------------------------
$courses = @(
  @{ key='ap'; slug='ap-biology'; name='AP Biology'; eyebrow='AP Biology · Course page'
     lede='Interactive virtual labs, plus the Study Hub for CED review and AP-style practice questions.'
     sections=@(
       @{ id='simulations'; title='Simulations'; note='Change the conditions, predict what will happen, then explain it.'; more=@{ text='See all with previews'; href='/ap-biology/simulations' }; cards=@(
          @{ unit='Unit 1 · Chemistry of Life';          title='Protein Structure';             href='/ap-biology/simulations/protein-structure';        text='Fold an amino acid chain step by step and see how R-group interactions shape the protein.' },
          @{ unit='Unit 2 · Cell Structure and Function'; title='Membrane Transport';           href='/ap-biology/simulations/membrane-transport';       text='See which molecules cross the membrane, how they cross, and which way they go.' },
          @{ unit='Unit 2 · Cell Structure and Function'; title='Tonicity and Water Potential'; href='/ap-biology/simulations/tonicity';                 text='Put animal and plant cells in different solutions and calculate the water potential.' },
          @{ unit='Unit 3 · Cellular Energetics';        title='Electron Transport Chain';      href='/ap-biology/simulations/electron-transport-chain'; text='Follow electrons through the chain, watch protons build up, and see ATP synthase make ATP.' },
          @{ unit='Unit 4 · Cell Communication';         title='Cell Communication';            href='/ap-biology/simulations/cell-communication';       text='Send a signal to a cell and follow it through reception, transduction and response.' },
          @{ unit='Unit 4 · Cell Cycle';                 title='Cell Cycle Regulators';         href='/ap-biology/simulations/cell-cycle-mitosis';       text='Raise and lower cyclin and see how Cdk and MPF move the cell through interphase and mitosis.' },
          @{ unit='Unit 4 · Feedback';                   title='Feedback Loops';                href='/ap-biology/simulations/feedback';                 text='Disturb homeostasis and track which gland responds, which hormone it releases, and what changes in the body.' }
       ) },
       @{ id='study-hub'; title='Study Hub'; note='CED objectives and AP-style multiple choice and free response. Progress is saved in your browser.'; cards=@(
          @{ unit='Units 1–8 · Study & practice'; title='Study Hub'; href='/ap-biology/study-hub'; text='Pick a unit and topic to review the objectives and practice AP-style questions.'; tags=@('CED objectives','Multiple choice','Free response') }
       ) },
       @{ id='review'; title='Review stations (printable)'; note='PDFs for the Unit 1–4 review stations.'; cards=@(
          @{ unit='Units 1–4 · Review'; title='Student handout';  href='/ap-biology/review/unit-1-4-review-student-handout.pdf'; text='The handout students fill in as they rotate through the stations.'; tags=@('PDF') },
          @{ unit='Units 1–4 · Review'; title='Station cards';    href='/ap-biology/review/unit-1-4-review-station-cards.pdf';   text='The question cards for each station.'; tags=@('PDF') }
       ) }
     ) },
  @{ key='chem'; slug='chemistry'; name='Chemistry'; eyebrow='Chemistry · Course page'
     lede='Interactive simulations, plus a study and practice page for each unit built on the "I can" learning targets.'
     sections=@(
       @{ id='simulations'; title='Simulations'; note='Hands-on models you can change and explore.'; cards=@(
          @{ unit='Unit 3 · Atoms & Elements';      title='Periodic Table Explorer'; href='/chemistry/simulations/periodic-table-explorer'; text='An accessible periodic table (magnify, text size, high contrast) with atomic structure and classification questions.' },
          @{ unit='Unit 4 · Molecules & Compounds'; title='Lewis Structure Lab';     href='/chemistry/simulations/lewis-structure';          text='Build the molecule from the parts tray, then press Check.' }
       ) },
       @{ id='practice'; title='Study & practice'; note='One page per unit: a refresher, Basic and Challenge questions for each learning target. Progress is saved in your browser.'; cards=@(
          @{ unit='Unit 1'; title='Energy & Matter';        href='/chemistry/practice/unit-1-energy-matter';         text='Forms of energy, heat relationships (q = mcΔT) and calorimetry.'; tags=@('LT 1.1–1.3') },
          @{ unit='Unit 2'; title='Heat in the Earth System'; href='/chemistry/practice/unit-2-heat-earth-system';   text='Geoscience data, Earth''s interior, and heat transfer.'; tags=@('LT 2.1–2.3') },
          @{ unit='Unit 3'; title='Atoms & Elements';       href='/chemistry/practice/unit-3-atoms-elements';        text='Atomic structure, average atomic mass, electron configurations (PES) and periodic trends.'; tags=@('LT 3.1–3.4') },
          @{ unit='Unit 3'; title='Periodic Trends Investigation'; href='/chemistry/practice/periodic-trends';      text='Use data and coulombic attraction to investigate atomic radius, ionization energy and electronegativity.'; tags=@('Investigation') },
          @{ unit='Unit 4'; title='Molecules & Compounds';  href='/chemistry/practice/unit-4-molecules-compounds';  text='Bond types, Lewis structures, and ionic compounds.'; tags=@('LT 4.1–4.3') }
       ) }
     ) }
)

# ---------------------------------------------------------------------------------------------------------
# 3. SHARED PIECES
# ---------------------------------------------------------------------------------------------------------
$siteName = 'Science Classes'

# Top bar added to every page. Its colors use each page's own CSS variables so it follows light and dark mode
# (simulations: --ink/--muted/--line/--accent; Study Hub: --text-main/...; the Periodic Trends page: --head/--mute/--a).
$navCss = @'
<style>
.site-nav{--sn-ink:var(--ink,var(--text-main,var(--head,#17202A)));--sn-muted:var(--muted,var(--text-muted,var(--mute,#566271)));--sn-line:var(--line,var(--border-color,#D5DBE2));--sn-accent:var(--accent,var(--primary,var(--a,#2550C0)));
  display:flex;align-items:center;justify-content:space-between;gap:6px 12px;flex-wrap:wrap;width:100%;box-sizing:border-box;margin:0 auto 14px;padding:0 0 10px;border-bottom:1px solid var(--sn-line);font-family:"JetBrains Mono",Consolas,monospace;font-size:.8rem;letter-spacing:.04em;text-align:left}
.site-nav a{color:var(--sn-muted);text-decoration:none;padding:4px 2px;border-bottom:2px solid transparent}
.site-nav a:hover{color:var(--sn-ink)}
.site-nav a[aria-current="page"]{color:var(--sn-ink);border-bottom-color:var(--sn-accent)}
.site-nav .site-brand{font-weight:600;color:var(--sn-ink);text-transform:uppercase;letter-spacing:.08em}
.site-nav .site-links,.site-nav .site-sub{display:flex;gap:16px;flex-wrap:wrap}
.site-nav .site-sub{flex-basis:100%;font-size:.76rem}
.site-nav a:focus-visible{outline:3px solid var(--sn-accent);outline-offset:2px}
</style>
'@

$courseSubs = @{
  ap   = @( @{ id='sims'; text='Simulations'; href='/ap-biology/simulations' }, @{ id='study'; text='Study Hub'; href='/ap-biology/study-hub' }, @{ id='review'; text='Review stations'; href='/ap-biology#review' } )
  chem = @( @{ id='sims'; text='Simulations'; href='/chemistry#simulations' }, @{ id='practice'; text='Study & practice'; href='/chemistry#practice' } )
}
$courseNames = @{ ap='AP Biology'; chem='Chemistry' }
$courseHref  = @{ ap='/ap-biology'; chem='/chemistry' }

# $course: 'ap' | 'chem' | ''.  $section: which sub-link is current (pages only).  $width: content width, for pages
# where the bar sits outside the page's own centered column.  $flush: the page has no side padding of its own.
function Get-Nav($course, $section, $width, $flush){
  $links = ''
  foreach($k in 'ap','chem'){
    $cur = if($course -eq $k){ ' aria-current="page"' } else { '' }
    # on a course's own landing page the course link is current; on its sub-pages the sub-link is
    if($course -eq $k -and $section){ $cur = '' }
    $links += "<a href=`"$($courseHref[$k])`"$cur>$($courseNames[$k])</a>"
  }
  $sub = ''
  if($course){
    $sub = '<span class="site-sub">'
    foreach($s in $courseSubs[$course]){
      $cur = if($section -eq $s.id){ ' aria-current="page"' } else { '' }
      $sub += "<a href=`"$($s.href)`"$cur>$([System.Net.WebUtility]::HtmlEncode($s.text))</a>"
    }
    $sub += '</span>'
  }
  $style = ''
  if($width){ $style += "max-width:$width;" }
  if($flush){ $style += 'padding:12px 16px 10px;' }
  if($style){ $style = " style=`"$style`"" }
  "<nav class=`"site-nav`"$style aria-label=`"Site`"><a class=`"site-brand`" href=`"/`">$siteName</a><span class=`"site-links`">$links</span>$sub</nav>"
}

# A small flask icon for the browser tab (inline, so no extra file is needed).
$favicon = '<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 32 32%27%3E%3Cpath d=%27M12 3h8M13 3v9L6 26a2 2 0 0 0 2 3h16a2 2 0 0 0 2-3l-7-14V3%27 fill=%27none%27 stroke=%27%232550C0%27 stroke-width=%272.5%27 stroke-linejoin=%27round%27/%3E%3Cpath d=%27M9 21h14l3 5a2 2 0 0 1-2 3H8a2 2 0 0 1-2-3z%27 fill=%27%232550C0%27/%3E%3C/svg%3E">'

# Styles for the pages generated here (home + course pages): the same "lab bench" look as the simulations.
$pageCss = @'
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Atkinson+Hyperlegible:ital,wght@0,400;0,700;1,400&family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,800&family=JetBrains+Mono:wght@400;600&display=swap">
<style>
:root{
  --bg:#F2F4F6; --surface:#FFFFFF; --ink:#17202A; --muted:#566271; --line:#D5DBE2;
  --accent:#2550C0; --accent-soft:#E8EEFC; --stage:#F7F9FB;
  --cyto:#FFF3E6; --mem:#D9805A; --nuc:#EFE8FA; --env:#8E7CC3; --c1:#3F6FD1; --c2:#22968C; --cq:#E3902F; --hplus:#F5C518;
  --atomO:#D9534F; --atomH:#8FA3B8; --ok:#1C7347; --ok-soft:#EAF6EE;
  --f-display:"Bricolage Grotesque","Segoe UI",system-ui,sans-serif;
  --f-body:"Atkinson Hyperlegible","Segoe UI",system-ui,sans-serif;
  --f-mono:"JetBrains Mono",Consolas,"Courier New",monospace;
}
@media (prefers-color-scheme: dark){:root:not([data-theme="light"]){
  --bg:#10151B; --surface:#18202A; --ink:#E5EAF0; --muted:#9AA6B3; --line:#2B3644;
  --accent:#8AA8FF; --accent-soft:#1E2A47; --stage:#141B22;
  --cyto:#2E241B; --nuc:#251E33; --env:#9C8AD6; --c1:#5C8BEA; --c2:#33B5AA; --cq:#EFA445;
  --atomO:#E2706C; --atomH:#9FB2C6; --ok:#62C792; --ok-soft:#173022;
  color-scheme:dark}}
:root[data-theme="dark"]{
  --bg:#10151B; --surface:#18202A; --ink:#E5EAF0; --muted:#9AA6B3; --line:#2B3644;
  --accent:#8AA8FF; --accent-soft:#1E2A47; --stage:#141B22;
  --cyto:#2E241B; --nuc:#251E33; --env:#9C8AD6; --c1:#5C8BEA; --c2:#33B5AA; --cq:#EFA445;
  --atomO:#E2706C; --atomH:#9FB2C6; --ok:#62C792; --ok-soft:#173022;
  color-scheme:dark}
*{box-sizing:border-box}
body{background:var(--bg);color:var(--ink);font-family:var(--f-body);font-size:15px;line-height:1.45;margin:0;
  padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px));padding-block:18px 40px}
.wrap{max-width:1040px;margin:0 auto;display:flex;flex-direction:column;gap:26px}
.eyebrow{font-family:var(--f-mono);font-size:.78rem;letter-spacing:.08em;text-transform:uppercase;color:var(--muted);margin:0 0 4px}
h1{font-family:var(--f-display);font-weight:800;font-size:clamp(2.1rem,6vw,3rem);margin:0;letter-spacing:-.01em;line-height:1.02;text-wrap:balance}
.sub{color:var(--muted);margin:8px 0 0;max-width:60ch;font-size:1.05rem}
a{color:var(--accent)}
a:focus-visible,.choice:focus-visible,.card:focus-visible{outline:3px solid var(--accent);outline-offset:3px}

/* home: two big course choices */
.choices{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px}
@media (max-width:760px){.choices{grid-template-columns:minmax(0,1fr)}}
.choice{display:flex;flex-direction:column;background:var(--surface);border:1px solid var(--line);border-radius:14px;overflow:hidden;
  color:inherit;text-decoration:none;transition:border-color .15s, transform .15s, box-shadow .15s}
.choice:hover{border-color:var(--ink);transform:translateY(-2px);box-shadow:0 12px 28px rgba(15,25,40,.12)}
.preview{background:var(--stage);border-bottom:1px solid var(--line);aspect-ratio:16/8}
.preview svg{display:block;width:100%;height:100%}
.body{display:flex;flex-direction:column;gap:10px;padding:20px 22px 22px;flex:1}
.kind{font-family:var(--f-mono);font-size:.74rem;font-weight:600;text-transform:uppercase;letter-spacing:.08em;color:var(--muted)}
.choice h2{font-family:var(--f-display);font-weight:800;font-size:1.9rem;line-height:1.05;margin:0}
.choice p{margin:0;color:var(--muted);max-width:52ch}
.chips{display:flex;flex-wrap:wrap;gap:6px}
.chip{font-family:var(--f-mono);font-size:.72rem;font-weight:600;padding:3px 8px;border-radius:10px;border:1px solid var(--line);color:var(--ink);background:var(--bg)}
.go{margin-top:auto;padding-top:10px}
.btn{display:inline-flex;align-items:center;gap:8px;background:var(--ink);color:var(--surface);border-radius:8px;padding:10px 16px;font-weight:700;font-size:.95rem}
.choice:hover .btn{background:var(--accent)}
.btn svg{width:16px;height:16px}

/* course pages: sections of cards */
section.group{display:flex;flex-direction:column;gap:12px;scroll-margin-top:12px}
.group-head{display:flex;align-items:baseline;justify-content:space-between;gap:8px 16px;flex-wrap:wrap}
.group h2{font-family:var(--f-display);font-weight:800;font-size:1.5rem;line-height:1.1;margin:0}
.note{color:var(--muted);margin:0;max-width:70ch}
.more{font-family:var(--f-mono);font-size:.8rem;font-weight:600}
.cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(270px,1fr));gap:14px}
.card{display:flex;flex-direction:column;gap:8px;background:var(--surface);border:1px solid var(--line);border-radius:12px;padding:16px 18px;color:inherit;text-decoration:none;
  transition:border-color .15s, transform .15s, box-shadow .15s}
.card:hover{border-color:var(--ink);transform:translateY(-2px);box-shadow:0 10px 24px rgba(15,25,40,.10)}
.card .unit{font-family:var(--f-mono);font-size:.72rem;font-weight:600;text-transform:uppercase;letter-spacing:.07em;color:var(--muted)}
.card h3{font-family:var(--f-display);font-weight:800;font-size:1.25rem;line-height:1.15;margin:0}
.card p{margin:0;color:var(--muted)}
.card .chips{margin-top:auto;padding-top:4px}
footer{font-size:.84rem;color:var(--muted)}
@media (prefers-reduced-motion:reduce){*{transition:none!important}.choice:hover,.card:hover{transform:none}}
</style>
'@

$arrow = '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 8h10M9 4l4 4-4 4"/></svg>'
function Enc($s){ [System.Net.WebUtility]::HtmlEncode($s) }

# A complete page around some body HTML.
function New-Page($title, $desc, $nav, $bodyHtml){
@"
<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>$(Enc $title)</title>
<meta name="description" content="$(Enc $desc)">
$favicon
$pageCss
$navCss
<div class="wrap">
$nav
$bodyHtml
</div>
"@
}

# ---------------------------------------------------------------------------------------------------------
# 4. BUILD
# ---------------------------------------------------------------------------------------------------------
if(Test-Path $site){ Remove-Item $site -Recurse -Force }
New-Item -ItemType Directory -Force $site | Out-Null

function Write-Out($rel, $text){
  $p = Join-Path $site $rel
  New-Item -ItemType Directory -Force (Split-Path -Parent $p) | Out-Null
  [IO.File]::WriteAllText($p, $text, $utf8)
}

# 4a. The existing pages, with the site bar added.
foreach($p in $pages){
  $srcPath = Join-Path $root $p.src
  if(-not (Test-Path -LiteralPath $srcPath)){ throw "Missing source: $($p.src)" }
  $html = [IO.File]::ReadAllText($srcPath, $utf8)

  # A complete page header. Some pages were written as fragments (the Claude viewer adds the rest); a normal web
  # server sends the file as-is, so add the doctype, language, character set and viewport where they are missing.
  if($html -notmatch '(?i)<!DOCTYPE'){
    $head = "<!DOCTYPE html>`n<html lang=`"en`">`n<meta charset=`"utf-8`">`n"
    if($html -notmatch 'name="viewport"'){ $head += "<meta name=`"viewport`" content=`"width=device-width, initial-scale=1`">`n" }
    $html = $head + $html
  }
  $html = $html -replace '<meta name="claude:viewport-fit-sides" content="cover">\r?\n?', ''

  # The bar's styles and the tab icon, in the page head.
  $headBits = "$navCss`n$favicon`n"
  if($html -match '</head>'){ $html = $html -replace '</head>', ($headBits + '</head>') }
  else { $i = $html.IndexOf('<style>'); if($i -lt 0){ throw "No <style> or </head> in $($p.src)" }; $html = $html.Insert($i, $headBits) }

  # The bar itself, just above the page's own <header>; pages with no <header> get it right after <body>.
  $i = $html.IndexOf('<header')
  if($i -ge 0){
    $html = $html.Insert($i, (Get-Nav $p.course $p.section $p.width $false) + "`n")
  } else {
    $m = [regex]::Match($html, '<body[^>]*>')
    if(-not $m.Success){ throw "No <header> or <body> in $($p.src)" }
    $html = $html.Insert($m.Index + $m.Length, "`n" + (Get-Nav $p.course $p.section '1040px' $true) + "`n")
  }

  # The AP Bio simulations hub: tiles go to the simulations on this site, in the same tab.
  if($p.out -eq 'ap-biology\simulations\index.html'){
    $html = $html -replace 'https://sites\.google\.com/iusd\.org/phsapbiology/simulations/', '/ap-biology/simulations/'
    $html = $html -replace ' target="_blank" rel="noopener"', ''
    $html = $html -replace '<footer>Each simulation opens in a new tab\.</footer>', '<footer>Reviewing for a test? Open the <a href="/ap-biology/study-hub">Study Hub</a> for CED objectives and AP-style practice questions.</footer>'
    if($html -match 'sites\.google\.com'){ throw 'A Google Sites link is left in the AP Bio simulations hub.' }
  }

  Write-Out $p.out $html
  Write-Host ("  {0,-62} <- {1}" -f $p.out, $p.src)
}

# 4b. Files copied as they are.
foreach($f in $files){
  $srcPath = Join-Path $root $f.src
  if(-not (Test-Path -LiteralPath $srcPath)){ throw "Missing source: $($f.src)" }
  $dest = Join-Path $site $f.out
  New-Item -ItemType Directory -Force (Split-Path -Parent $dest) | Out-Null
  Copy-Item -LiteralPath $srcPath -Destination $dest
  Write-Host ("  {0,-62} <- {1}" -f $f.out, $f.src)
}

# 4c. Course landing pages (/ap-biology and /chemistry), from $courses.
foreach($c in $courses){
  $secHtml = ''
  foreach($s in $c.sections){
    $cards = ''
    foreach($k in $s.cards){
      $tags = ''
      if($k.tags){ $tags = '<div class="chips">' + (($k.tags | ForEach-Object { '<span class="chip">' + (Enc $_) + '</span>' }) -join '') + '</div>' }
      $ext = if($k.href -like '*.pdf'){ ' target="_blank" rel="noopener"' } else { '' }
      $cards += "<a class=`"card`" href=`"$($k.href)`"$ext><span class=`"unit`">$(Enc $k.unit)</span><h3>$(Enc $k.title)</h3><p>$(Enc $k.text)</p>$tags</a>`n"
    }
    $more = ''
    if($s.more){ $more = "<a class=`"more`" href=`"$($s.more.href)`">$(Enc $s.more.text) &rarr;</a>" }
    $secHtml += "<section class=`"group`" id=`"$($s.id)`" aria-labelledby=`"h-$($s.id)`"><div class=`"group-head`"><h2 id=`"h-$($s.id)`">$(Enc $s.title)</h2>$more</div><p class=`"note`">$(Enc $s.note)</p><div class=`"cards`">`n$cards</div></section>`n"
  }
  $body = @"
<header>
  <p class="eyebrow">$(Enc $c.eyebrow)</p>
  <h1>$(Enc $c.name)</h1>
  <p class="sub">$(Enc $c.lede)</p>
</header>
<main style="display:flex;flex-direction:column;gap:30px">
$secHtml</main>
<footer>Everything runs in your browser; no sign-in needed. <a href="/">Back to all classes</a></footer>
"@
  Write-Out "$($c.slug)\index.html" (New-Page "$($c.name) · $siteName" $c.lede (Get-Nav $c.key '' $null $false) $body)
  Write-Host ("  {0,-62} <- generated" -f "$($c.slug)\index.html")
}

# 4d. Home page (/): choose a course.
$apPreview = @'
<svg viewBox="0 0 480 240"><circle cx="240" cy="130" r="92" fill="var(--cyto)" stroke="var(--mem)" stroke-width="7"/><circle cx="262" cy="122" r="32" fill="var(--nuc)" stroke="var(--env)" stroke-width="3"/><rect x="140" y="104" width="22" height="46" rx="8" fill="var(--c1)"/><g fill="var(--c2)"><circle cx="96" cy="96" r="7"/><circle cx="72" cy="150" r="7"/><circle cx="120" cy="190" r="7"/><circle cx="196" cy="160" r="6"/></g><g fill="var(--cq)"><circle cx="380" cy="70" r="7"/><circle cx="408" cy="150" r="7"/><circle cx="360" cy="196" r="7"/><circle cx="300" cy="176" r="6"/></g><g fill="var(--hplus)"><circle cx="60" cy="60" r="5"/><circle cx="430" cy="210" r="5"/><circle cx="210" cy="70" r="5"/></g><path d="M104 127h30" stroke="var(--c1)" stroke-width="3" stroke-linecap="round"/><path d="M126 119l9 8-9 8" fill="none" stroke="var(--c1)" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/></svg>
'@
# Chemistry: a water molecule (O with two H), a bond angle arc, and a few electrons.
$chemPreview = @'
<svg viewBox="0 0 480 240"><g stroke="var(--muted)" stroke-width="7" stroke-linecap="round"><path d="M240 112L170 168"/><path d="M240 112L310 168"/></g><circle cx="240" cy="112" r="44" fill="var(--atomO)"/><circle cx="170" cy="168" r="26" fill="var(--atomH)"/><circle cx="310" cy="168" r="26" fill="var(--atomH)"/><path d="M212 150a38 38 0 0 0 56 0" fill="none" stroke="var(--ink)" stroke-width="2" stroke-dasharray="4 4" opacity=".6"/><g fill="var(--hplus)"><circle cx="90" cy="70" r="5"/><circle cx="400" cy="60" r="5"/><circle cx="420" cy="190" r="5"/><circle cx="60" cy="190" r="5"/></g><g fill="none" stroke="var(--c1)" stroke-width="2" opacity=".7"><ellipse cx="400" cy="60" rx="24" ry="9" transform="rotate(-25 400 60)"/><ellipse cx="90" cy="70" rx="24" ry="9" transform="rotate(25 90 70)"/></g></svg>
'@
$homeChoices = @(
  @{ href='/ap-biology'; kind='AP course'; title='AP Biology'; preview=$apPreview;
     text='Virtual labs on membranes, energetics, cell signaling and the cell cycle, plus the Study Hub for AP-style practice.'; chips=@('Simulations','Study Hub','Review stations'); btn='Open AP Biology' },
  @{ href='/chemistry'; kind='Chemistry'; title='Chemistry'; preview=$chemPreview;
     text='Simulations for the periodic table and Lewis structures, plus a study and practice page for every unit.'; chips=@('Simulations','Unit practice','Learning targets'); btn='Open Chemistry' }
)
$choiceHtml = ''
foreach($h in $homeChoices){
  $chips = ($h.chips | ForEach-Object { '<span class="chip">' + (Enc $_) + '</span>' }) -join ''
  $choiceHtml += "<a class=`"choice`" href=`"$($h.href)`"><div class=`"preview`" aria-hidden=`"true`">$($h.preview)</div><div class=`"body`"><span class=`"kind`">$(Enc $h.kind)</span><h2>$(Enc $h.title)</h2><p>$(Enc $h.text)</p><div class=`"chips`">$chips</div><div class=`"go`"><span class=`"btn`">$(Enc $h.btn) $arrow</span></div></div></a>`n"
}
$homeBody = @"
<header>
  <p class="eyebrow">Home</p>
  <h1>$siteName</h1>
  <p class="sub">Interactive simulations, study pages and practice problems. Pick your class.</p>
</header>
<main class="choices">
$choiceHtml</main>
<footer>Everything runs in your browser; no sign-in needed.</footer>
"@
Write-Out 'index.html' (New-Page $siteName 'Interactive simulations, study pages and practice problems for AP Biology and Chemistry.' (Get-Nav '' '' $null $false) $homeBody)
Write-Host ("  {0,-62} <- generated" -f 'index.html')

# 4e. A friendly "page not found" page (Vercel shows 404.html automatically).
$nfBody = @"
<header><h1>Page not found</h1><p class="sub">That page doesn't exist. Go to the <a href="/">home page</a>, <a href="/ap-biology">AP Biology</a> or <a href="/chemistry">Chemistry</a>.</p></header>
"@
Write-Out '404.html' (New-Page 'Page not found' 'Page not found' (Get-Nav '' '' $null $false) $nfBody)

# 4f. Vercel settings: addresses without ".html" and without a trailing slash.
Write-Out 'vercel.json' "{`n  `"cleanUrls`": true,`n  `"trailingSlash`": false`n}`n"

# 4g. Safety checks: every internal link on the generated pages must point at a page that was built.
$built = Get-ChildItem $site -Recurse -File | ForEach-Object { $_.FullName.Substring($site.Length).Replace('\','/') }
$known = @{ '/' = 1 }
foreach($b in $built){
  $u = $b -replace '/index\.html$','' -replace '\.html$',''
  if($u -eq ''){ $u = '/' }
  $known[$u] = 1; $known[$b] = 1
}
$bad = @()
foreach($b in $built | Where-Object { $_ -like '*.html' }){
  $t = [IO.File]::ReadAllText((Join-Path $site $b.TrimStart('/').Replace('/','\')), $utf8)
  foreach($m in [regex]::Matches($t, 'href="(/[^"#]*)')){
    $h = $m.Groups[1].Value
    if(-not $known.ContainsKey($h)){ $bad += "$b -> $h" }
  }
}
if($bad.Count){ throw ("Broken internal links:`n" + (($bad | Sort-Object -Unique) -join "`n")) }

Write-Host "Built $($pages.Count) pages + $($files.Count) PDFs + course pages + home + 404.html + vercel.json in $site. Internal links OK."
