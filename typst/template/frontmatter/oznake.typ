#import "../prelude.typ": *

// Symbols of the base thesis, the last list of the front matter (see
// `outlines:` in main.typ). Remove the rows that are not used and add the
// symbols of this thesis: those used in more than one place, not the ones
// that live inside one algorithm or one sentence. Take the file out of
// `outlines:` to leave the list out.
#let group(title) = table.cell(colspan: 2, inset: (top: 0.9em, bottom: 0.3em), strong(title))

// The last of the lists of the front matter, on a page of its own.
#pagebreak(weak: true)

= Ознаке <symbols>

#table(
  columns: (auto, 1fr),
  align: (left, right),
  stroke: none,
  inset: (x: 0.5em, y: 0.32em),
  table.header[Ознака][Значење],
  table.hline(stroke: 0.4pt),

  group[Граф и претрага],
  [$G = (V, E)$], [граф са скупом чворова $V$ и скупом грана $E$],
  [$abs(V)$, $abs(E)$], [број чворова и број грана],
  [$deg(u)$], [степен чвора $u$],
  [$overline(d)$], [просечан степен, $2 abs(E) slash abs(V)$],
  [$s$], [изворни чвор претраге],
  [$dist[v]$], [најмањи број грана на путу од $s$ до $v$],
  [$v_0, ..., v_(m-1)$], [редослед обраде чворова, $v_0 = s$],
  [$m$], [број обрађених чворова, $m = abs(V)$],

  group[Path ORAM и кодирање графа],
  [$N$], [број логичких блокова],
  [$b$], [логички блок],
  [$L$], [висина стабла, $L = ceil(log_2 N)$],
  [$Z$], [број места за блокове у једном чвору стабла (#en[bucket])],
  [$x$], [лист стабла],
  [$P(x)$], [путања од корена до листа $x$],
  [$S$], [#en[stash], простор клијента за блокове који нису у стаблу],
  [$pos[b]$], [лист који #en[position map] додељује блоку $b$],
  [$Access("op", b)$], [логички приступ блоку $b$, читање или упис],
  [$f(u)$], [идентификатор првог #en[slot] блока чвора $u$],
  [$D$], [број #en[dummy] блокова],
  [$r$], [величина шифрованог #en[bucket]-а у бајтовима],
  [$w$], [број бајтова по једном логичком приступу],

  group[Допуна и напад],
  [$B$], [фиксни буџет, највећи степен у графу],
  [$F(s)$], [уочљиви #en[fingerprint] упита из извора $s$],
  [$o$], [низ величина #en[burst]-ова који нападач посматра],
  [$C$], [скуп кандидата за извор, $C = V$],
  [$T(o)$], [#en[tie] група, скуп кандидата чији је #en[fingerprint] једнак $o$],
  [$t$], [величина #en[tie] групе],

  group[Мере],
  [$q_1, ..., q_n$], [тестни извори],
  [$t_i$], [величина #en[tie] групе за упит из $q_i$],
  [$p$], [просечан #en[top-1] успех напада],
  [$overline(t)$], [просечна величина #en[tie] групе],
  [$U$], [удео кандидата са јединственим #en[fingerprint]-ом],
  [$delta$], [удео лажних приступа],
)
