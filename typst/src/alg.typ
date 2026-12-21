// Algorithms of the thesis, as figures of kind "algorithm" (see
// `algorithm` and `procedure` in prelude.typ). Each is named as its label
// in the thesis, which the document attaches:
//   #alg.path() <alg:path>
//
// Every algorithm takes `caption` (auto is that of the thesis) and
// `placement` (`top` floats it to the top of a page).
//
// Where one algorithm refers to another, the reference is printed only if
// the document has a figure with that label, so any subset can be used.
//
// Imports are inside the functions, so this module exports only the
// algorithms.

/// One logical access in Path ORAM, in six steps in words. The steps that
/// the text refers to are labelled `<step:read-path>`, `<step:remap>`,
/// `<step:write-back>` and `<step:write-path>`.
///
/// ```typ
/// #alg.access() <alg:access>
/// #alg.access(caption: [Приступ#only-in-text[ @stefanovRetrospectivePathORAM2020]]) <alg:access>
///
/// Сервер учествује само у @step:read-path[корацима] и @step:write-path[].
/// ```
#let access(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  procedure(
  caption: if caption == auto [Један логички приступ у Path ORAM-у, $Access("op", b)$] else { caption },
  placement: placement,
  [
    / Улаз: операција $"op"$, блок $b$; за упис и нови садржај блока
    / Излаз: садржај блока $b$
  ],
  [#en[Position map] даје лист $x$ који је тренутно додијељен блоку $b$.],
  step(<step:read-path>)[Са сервера се чита цијела путања $P(x)$; сви стварни блокови са ње прелазе у $S$.],
  [Блок $b$ се проналази у $S$ и над њим се извршава читање или упис.],
  step(<step:remap>)[Блоку $b$ додјељује се нови насумичан лист и #en[position map] се ажурира.],
  step(<step:write-back>)[Блокови из $S$ враћају се на путању $P(x)$, од листа ка коријену. Блок смије да се упише у чвор стабла само ако се тај чвор налази и на путањи до листа који му је тренутно додијељен. У сваки чвор уписује се највише $Z$ блокова, а остали остају у $S$.],
  step(<step:write-path>)[Преостала мјеста допуњавају се празним записима, а сви чворови путање поново се шифрују и уписују на сервер.],
)
}

/// Breadth-first search over Path ORAM in the naive and the mitigated mode.
/// Its lines are labelled `<line:pad-first>` and `<line:pad-last>` (the
/// padding loop).
///
/// ```typ
/// #alg.oram-bfs(placement: top) <alg:oram-bfs>
///
/// Редови @line:pad-first[]–@line:pad-last[] се не извршавају ...
/// ```
#let oram-bfs(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Претрага у ширину над Path ORAM-ом] else { caption },
  placement: placement,
  [
    / Улаз: ORAM са кодираним графом, извор $s$; у режиму #en[mitigated] и буџет $B$
    / Излаз: низ $dist$, редослијед обраде и низ величина #en[burst]-ова $F$
  ],
)[
  + $dist[s] <- 0$; #h(0.4em) $Q <- (s)$; #h(0.4em) $F <- ()$
  + *док* $Q$ није празан
    + $u <-$ први елемент из $Q$; допиши $u$ у редослијед обраде
    + $(deg(u), f(u)) <- Access("read", u)$
    + $k <- 1$
    + *за* $i = 0, ..., deg(u) - 1$
      + $v <- Access("read", f(u) + i)$
      + $k <- k + 1$
      + *ако* $dist[v]$ није одређен
        + $dist[v] <- dist[u] + 1$; додај $v$ на крај $Q$
    + #line-label(<line:pad-first>) *за* $i = deg(u), ..., B - 1$ #h(1fr) #text(size: 0.9em)[само #en[mitigated]]
      + $Access("read", b)$, гдје је $b$ насумично изабран #en[dummy] блок
      + #line-label(<line:pad-last>) $k <- k + 1$
    + допиши $k$ на крај $F$
  + *врати* $dist$, редослијед обраде и $F$
]
}

/// Preparation of the graph from an edge list: largest component, vertices
/// renumbered, sorted adjacency lists.
///
/// ```typ
/// #alg.load() <alg:load>
/// ```
#let load(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Припрема графа] else { caption },
  placement: placement,
  [
    / Улаз: датотека у којој сваки ред наводи једну грану као пар изворних идентификатора
    / Излаз: уређене листе сусједа графа $G$
  ],
)[
  + $E <-$ празан скуп
  + *за* сваки ред датотеке, са идентификаторима $a$ и $b$
    + *ако* је $a != b$
      + додај пар ${a, b}$ у $E$ #h(1fr) #text(size: 0.9em)[поновљене гране дају исти пар]
  + одреди повезане компоненте графа са гранама из $E$ и задржи највећу
  + чворовима те компоненте додијели идентификаторе $0, 1, ..., abs(V) - 1$, по растућем изворном идентификатору
  + *за* сваки чвор $u$
    + уреди сусједе чвора $u$ по растућем идентификатору
  + *врати* листе сусједа
]
}

/// Reference breadth-first search that also returns the processing order
/// and the burst sizes.
///
/// ```typ
/// #alg.bfs() <alg:bfs>
/// ```
#let bfs(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Претрага у ширину] else { caption },
  placement: placement,
  [
    / Улаз: уређене листе сусједа графа $G$, извор $s$
    / Излаз: низ $dist$, редослијед обраде и низ величина #en[burst]-ова $F$
  ],
)[
  + $dist[s] <- 0$; #h(0.4em) $Q <- (s)$; #h(0.4em) $F <- ()$
  + *док* $Q$ није празан
    + $u <-$ први елемент из $Q$; допиши $u$ у редослијед обраде
    + допиши $1 + deg(u)$ на крај $F$
    + *за* сваког сусједа $v$ чвора $u$, по растућем идентификатору
      + *ако* $dist[v]$ није одређен
        + $dist[v] <- dist[u] + 1$; додај $v$ на крај $Q$
  + *врати* $dist$, редослијед обраде и $F$
]
}

/// Encoding of the graph into header, slot and dummy blocks.
///
/// ```typ
/// #alg.encode() <alg:encode>
/// ```
#let encode(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Кодирање графа у блокове] else { caption },
  placement: placement,
  [
    / Улаз: уређене листе сусједа графа $G$, број #en[dummy] блокова $D$
    / Излаз: низ од $N$ блокова, по растућем идентификатору
  ],
)[
  + $f <- abs(V)$
  + *за* $u = 0, ..., abs(V) - 1$
    + направи #en[header] блок са идентификатором $u$ и садржајем $(u, deg(u), f)$
    + *за* сваког сусједа $v$ чвора $u$, по растућем идентификатору
      + направи #en[slot] блок са идентификатором $f$ и садржајем $(u, v)$
      + $f <- f + 1$
  + *за* $j = 0, ..., D - 1$
    + направи #en[dummy] блок са идентификатором $f + j$
  + *врати* све блокове по растућем идентификатору
]
}

/// Encryption of the record of one tree node with AES-GCM.
///
/// ```typ
/// #alg.encrypt() <alg:encrypt>
/// ```
#let encrypt(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Шифровање записа једног чвора стабла] else { caption },
  placement: placement,
  [
    / Улаз: $Z$ мјеста чвора стабла са индексом $n$, кључ
    / Излаз: запис чвора $n$
  ],
)[
  + $m <-$ свих $Z$ мјеста надовезаних у један низ бајтова; мјесто чине идентификатор блока и садржај
  + #en[nonce] $<-$ 12 насумичних бајтова
  + шифрат и #en[tag] $<-$ AES-GCM шифровање низа $m$ датим кључем и #en[nonce]-ом, са индексом $n$ као AAD
  + *врати* #en[nonce], шифрат и #en[tag], надовезане тим редом
]
}

/// Indices of the tree nodes on the path to a leaf.
///
/// ```typ
/// #alg.path() <alg:path>
/// ```
#let path(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Путања до листа] else { caption },
  placement: placement,
  [
    / Улаз: лист $x$, $0 <= x < 2^L$
    / Излаз: индекси чворова путање $P(x)$, од коријена до листа
  ],
)[
  + $n <- 2^L - 1 + x$
  + $P <- (n)$
  + *док* је $n != 0$
    + $n <- floor((n - 1) slash 2)$
    + допиши $n$ на почетак $P$
  + *врати* $P$
]
}

/// Writing the blocks of the stash back to the path that was read.
///
/// ```typ
/// #alg.evict() <alg:evict>
/// ```
#let evict(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Враћање блокова на путању] else { caption },
  placement: placement,
  [
    / Улаз: путања $P(x)$ чији су блокови прочитани у $S$
    / Излаз: нови записи путање на серверу; враћени блокови уклоњени су из $S$
  ],
)[
  + *за* сваки чвор $n$ путање $P(x)$, од листа ка коријену
    + $K <-$ блокови $b'$ из $S$ за које се $n$ налази на путањи $P(pos[b'])$
    + из $K$ узми највише $Z$ блокова са најмањим идентификаторима и уклони их из $S$
    + допуни их празним записима до $Z$ мјеста
    + шифруј тих $Z$ мјеста#see(<alg:encrypt>)
  + упиши на сервер нове записе свих чворова путање $P(x)$
  + забиљежи број блокова у $S$
  + *ако* је у $S$ више блокова него што ограничење допушта
    + прекини упит: извршавање је неважеће
]
}

/// One access to a block, as the prototype carries it out. Its lines that
/// read the path are labelled `<line:read-first>` and `<line:read-last>`.
///
/// ```typ
/// #alg.access-exact() <alg:access-exact>
/// ```
#let access-exact(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Приступ $Access("op", b)$ у прототипу] else { caption },
  placement: placement,
  [
    / Улаз: операција $"op"$, блок $b$; за упис и нови садржај блока
    / Излаз: садржај блока $b$
  ],
)[
  + $x <- pos[b]$
  + #line-label(<line:read-first>) прочитај са сервера записе свих чворова путање $P(x)$#see(<alg:path>)
  + *за* сваки прочитани запис
    + #line-label(<line:read-last>) дешифруј га и све стварне блокове премјести у $S$
  + *ако* $b$ није у $S$
    + прекини извршавање: инваријанта је нарушена
  + *ако* је $"op" = "write"$
    + замијени садржај блока $b$ у $S$ новим садржајем
  + $d <-$ садржај блока $b$ у $S$
  + $pos[b] <-$ насумично изабран лист
  + врати блокове из $S$ на путању $P(x)$#see(<alg:evict>)
  + *врати* $d$
]
}

/// Creation of the tree and loading of the blocks of the graph.
///
/// ```typ
/// #alg.init() <alg:init>
/// ```
#let init(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Почетно пуњење стабла] else { caption },
  placement: placement,
  [
    / Улаз: блокови графа#see(<alg:encode>)
    / Излаз: стабло на серверу, $pos$ и $S$
  ],
)[
  + $L <-$ најмањи број за који је $2^L >= N$
  + упиши на сервер $2^(L+1) - 1$ записа, сваки са $Z$ празних мјеста#see(<alg:encrypt>)
  + $S <-$ празан; #h(0.4em) $pos <-$ празна
  + *за* сваки блок $b$, по растућем идентификатору
    + $x <-$ насумично изабран лист; #h(0.4em) $pos[b] <- x$
    + додај $b$ у $S$
    + прочитај путању $P(x)$ у $S$#if-used(<alg:access-exact>)[ (редови @line:read-first[]–@line:read-last[] @alg:access-exact[алгоритма])]
    + врати блокове из $S$ на путању $P(x)$#see(<alg:evict>)
  + провјери инваријанту#see(<alg:invariant>)
  + обриши запис сервера и забиљежена заузећа $S$
]
}

/// Check of the Path ORAM invariant over the whole tree.
///
/// ```typ
/// #alg.invariant() <alg:invariant>
/// ```
#let invariant(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Провјера инваријанте Path ORAM-а] else { caption },
  placement: placement,
  [
    / Улаз: стабло на серверу, $pos$ и $S$
    / Излаз: потврда да инваријанта важи или грешка
  ],
)[
  + $c[b] <- 0$ за сваки блок $b$ из $pos$
  + *за* сваки блок $b$ из $S$
    + $c[b] <- c[b] + 1$
  + *за* сваки чвор стабла $n$
    + дешифруј запис чвора $n$; *ако* нема тачно $Z$ мјеста, пријави грешку
    + *за* сваки стварни блок $b$ у чвору $n$
      + *ако* се $n$ не налази на путањи $P(pos[b])$, пријави грешку
      + $c[b] <- c[b] + 1$
  + *ако* је $c[b] != 1$ за неки блок $b$ или је пронађен блок којег нема у $pos$, пријави грешку
]
}

/// The attack: building the fingerprint database and finding the tie group.
///
/// ```typ
/// #alg.attack() <alg:attack>
/// ```
#let attack(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Напад: изградња базе и одређивање #en[tie] групе] else { caption },
  placement: placement,
  [
    / Улаз: граф $G$, посматрани низ $o$; у режиму #en[mitigated] и буџет $B$
    / Излаз: #en[tie] група $T(o)$ и њена величина $t$
  ],
)[
  + база $<-$ празна #h(1fr) #text(size: 0.9em)[припремна фаза]
  + *за* сваког кандидата $c in C$
    + изведи претрагу у ширину из $c$ над $G$#see(<alg:bfs>)\; нека је $v_0, ..., v_(m-1)$ редослијед обраде
    + *ако* се допуна не користи
      + $F <- (1 + deg(v_0), ..., 1 + deg(v_(m-1)))$
    + *иначе*
      + $F <- (1 + B, ..., 1 + B)$, са $m$ чланова
    + додај $c$ у скуп база$[F]$
  + $T <-$ база$[o]$ #h(1fr) #text(size: 0.9em)[фаза напада]
  + *врати* $T$ и $t = abs(T)$
]
}

/// Choice of the test sources of level A, ten per degree group.
///
/// ```typ
/// #alg.sources() <alg:sources>
/// ```
#let sources(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Избор тестних извора] else { caption },
  placement: placement,
  [
    / Улаз: граф $G$, генератор псеудослучајних бројева са утврђеном почетном вриједношћу
    / Излаз: низ од највише 100 тестних извора
  ],
)[
  + $R <-$ чворови графа $G$ уређени по пару $(deg(u), u)$
  + *за* $j = 0, ..., 9$
    + $R_j <-$ чланови низа $R$ на мјестима од $floor(j abs(V) slash 10)$ до $floor((j + 1) abs(V) slash 10) - 1$
    + из $R_j$ насумично изабери десет различитих чворова, или све ако их је мање од десет
    + допиши изабране чворове у излазни низ
  + *врати* излазни низ
]
}

/// Extraction of the connected subgraph of level B.
///
/// ```typ
/// #alg.subgraph() <alg:subgraph>
/// ```
#let subgraph(caption: auto, placement: none) = {
  import "prelude.typ": *
  import "core/xref.typ": *
  algorithm(
  caption: if caption == auto [Издвајање повезаног подграфа] else { caption },
  placement: placement,
  [
    / Улаз: уређене листе сусједа графа $G$
    / Излаз: уређене листе сусједа подграфа са највише 200 чворова
  ],
)[
  + центар $<-$ чвор чији је степен најближи просјечном степену графа $G$; међу више таквих онај са најмањим идентификатором
  + изведи претрагу у ширину из центра над $G$#see(<alg:bfs>)\; нека је $v_0, v_1, ...$ редослијед обраде
  + $V' <- {v_0, v_1, ..., v_199}$
  + чворовима из $V'$ додијели нове идентификаторе $0, 1, ..., 199$, по растућем старом идентификатору
  + *за* сваки чвор $u in V'$
    + сусједи чвора $u$ у подграфу $<-$ сусједи чвора $u$ у $G$ који припадају $V'$
    + уреди их по растућем новом идентификатору
  + *врати* листе сусједа подграфа
]
}
