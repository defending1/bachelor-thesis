# Peer Review: Capitolo 4 - Applicazioni modellistiche della decomposizione CP

Questo report contiene una revisione del Capitolo 4, focalizzata sulla fluidità del testo, la chiarezza dell'esposizione dei modelli e la correzione di alcuni refusi, includendo una risposta diretta al tuo `\todo` riguardante le figure dell'esperimento numerico.

## 1. Struttura, Stile e Filo Conduttore

Il capitolo presenta due ottime applicazioni pratiche che mostrano la potenza del Teorema di Kruskal sull'unicità della decomposizione CP. 
L'introduzione al capitolo contiene un `\todo{improve}` alla riga 11: "Nel primo esperimento il rango non sarà noto a priori e dovremo prima approssimarlo, per poi trovare una decomposizione. Nel secondo conosceremo il rango a priori". 
**Suggerimento di riscrittura:** L'attuale frase risulta un po' frammentata. Puoi riformularla per renderla più professionale e continua:
> *Nel primo scenario, il rango del tensore (corrispondente al numero di composti chimici) non è noto a priori; mostreremo dunque come stimarlo per ottenere una decomposizione fisicamente sensata. Nel secondo caso, dedicato alla separazione di segnali, il rango è invece determinato strutturalmente dal numero di sorgenti note.*

Inoltre, il passaggio dalla spettroscopia alla *blind source separation* (BSS) è molto netto. Potresti aggiungere una breve frase di raccordo all'inizio della Sezione 2, ad esempio: "Mentre nella spettroscopia fluorescente la decomposizione CP ci ha permesso di separare tracce chimiche, un problema matematicamente analogo si presenta nell'analisi dei segnali quando si desidera isolare sorgenti sovrapposte."

## 2. Risposta al TODO: Le figure dell'esperimento DS-CDMA

Alla riga 332 chiedi: `\todo{Cosa ne pensa di queste figure?}` riferendoti alle figure dell'esperimento sul rumore e sulla localizzazione delle antenne.

Le figure descritte (omini vs quadrati trasparenti) rappresentano una scelta comunicativa eccellente. Sostituire dei semplici punti (scatter plot) con l'uso di icone (omini per la stima, quadrati per le posizioni reali) rende l'esperimento estremamente intuitivo e facile da leggere anche per i non addetti ai lavori.
Alcuni consigli per assicurarti che la resa grafica sia perfetta:
* **Leggibilità del colore:** Assicurati che i colori scelti per distinguere i 4 o 5 utenti siano ben contrastati (evita combinazioni critiche per il daltonismo come rosso-verde, preferendo palette accessibili o variando anche le forme).
* **Deriva (Figure 4.7 e 4.8):** La scelta di numerare gli omini da 1 a 5 per mostrare l'evoluzione spaziale della stima al crescere del rumore $\sigma$ è molto elegante. Controlla solo che nella *legend* o nella *caption* sia esplicitato chiaramente che il numero sull'omino corrisponde allo step di rumore descritto in Tabella 4.1.
* In sintesi, l'approccio visivo è approvato in pieno: rende la tesi meno "arida" e valorizza i risultati algoritmici.

## 3. Terminologia Tecnica

* **ISI (Intersignal vs Intersymbol):** Alla riga 203-204 scrivi "Questi comportamenti sono noti in letteratura come ICI (*interchip interference*) e ISI (*intersignal interference*)." Solitamente nelle telecomunicazioni l'acronimo **ISI** sta per ***Intersymbol Interference*** (interferenza intersimbolica). Controlla la tua fonte di riferimento e, se confermato, correggi "intersignal" in "intersymbol".
* **Tabella 4.1:** Per $\sigma_5$ descrivi lo scenario come "Fortissime interferenze" (riga 280). Potrebbe suonare leggermente colloquiale. Un'alternativa più formale potrebbe essere "Degrado severo del segnale" o "Interferenza dominante".

## 4. Refusi Minori e Correzioni Puntuali

* **Riga 35-36:** "...nel quale sono presenti ci sono tre sostanze chimiche..." $\to$ Rimuovi la ripetizione: "...nel quale sono presenti tre sostanze chimiche..."
* **Riga 161:** "...l'obiettivo è eleaborare le registrazioni..." $\to$ "...l'obiettivo è elaborare le registrazioni..."
* **Riga 212:** "Il simbolo $ s_{kr} $ è trasmesso su molteplici frequenze; come risultato, vengono trasmesse simultaneamente $ J $ quantità..." $\to$ Assicurati che il soggetto concordi, potresti dire "...vengono trasmesse simultaneamente le $J$ quantità...".
* **Coerenza degli indici:** Nella prima parte usi $f$ per il rango (es. $\sum_{f=1}^r$), mentre nella seconda parte usi $r$ per il rango (es. $\sum_{r=1}^R$). Entrambe le scelte hanno perfettamente senso nei rispettivi contesti (chimica vs numero di utenti/sorgenti), ma tieni a mente questa variazione qualora unificassi le notazioni in introduzione al capitolo.
