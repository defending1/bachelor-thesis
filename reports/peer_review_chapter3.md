# Peer Review: Capitolo 3 - Applicazioni della CP alla complessità aritmetica

Questo report contiene una revisione del Capitolo 3, focalizzata sul filo conduttore, sulla correttezza formale della derivazione tensoriale e su aspetti di stile ed efficacia, in risposta alle tue richieste.

## 1. Filo conduttore (Struttura e Coesione)

Attualmente il capitolo procede con alcuni salti logici e riferimenti in avanti (es. citi i parametri di Strassen $r=7, n_0=2$ prima ancora di aver presentato l'algoritmo). Per rendere il filo conduttore più coeso e naturale, ti suggerisco questa riorganizzazione:

1. **Mappe multilineari e moltiplicazione matriciale:** Inizia definendo il prodotto come mappa bilineare e il suo tensore strutturale (attuale Sezione 1). *Il paragrafo "Rappresentazione in coordinate" starebbe effettivamente meglio nel Capitolo 1, essendo un preambolo di algebra multilineare pura.*
2. **Decomposizione low-rank di forme bilineari:** Sposta qui l'attuale Sezione 3. Mostra subito come il rango CP si traduca nel numero di moltiplicazioni non scalari (*active multiplications*).
3. **Complessità aritmetica e definizione di $\omega$:** Introduci i circuiti aritmetici, $L(\varphi)$ e l'esponente $\omega$. A questo punto il lettore sa cos'è il rango e perché è vantaggioso.
4. **Il rango come misura della complessità:** Unifica la parte di "Stimare la complessità nel caso generale" (dove dimostri $\omega \le \log_{n_0} r$) con il Teorema di Strassen. Questo blocco diventa il cuore teorico del capitolo: lega definitivamente il rango tensoriale all'esponente $\omega$.
5. **Algoritmi di moltiplicazione veloce:** Solo ora presenta il caso *naive* e l'algoritmo di Strassen. Il lettore ha tutti gli strumenti per capire perché Strassen ha $r=7$ e come questo si traduca in $\omega \le \log_2 7$.
6. **Stime, Algoritmi APA (Border Rank) ed Errore Algoritmico:** Mantieni queste sezioni alla fine, come naturale evoluzione (dal rango esatto al rango approssimato e alle conseguenze pratiche).

## 2. Derivazione del tensore (Caso Naive e Strassen)

Il testo attuale fa un po' di confusione nel passare dalla *bilinear computation* al tensore, raccogliendo degli scalari per produrre altri scalari ($c_{ij}$), invece di usare le basi vettoriali. Per rendere la derivazione inattaccabile, ti suggerisco di inserire una premessa e usare la base canonica delle matrici.

**Premessa da inserire (L'abuso di notazione):**
Aggiungi questo *Remark* per chiarire la notazione delle basi duali:
> *Con un comune abuso di notazione, nel definire il tensore strutturale identificheremo l'entrata scalare $a_{ij}$ con il funzionale lineare ad essa associato in $U^*$, ovvero l'elemento della base duale che estrae la coordinata $(i,j)$ dalla matrice. Lo stesso vale per $b_{kl}$ in $V^*$ e, se consideriamo la forma trilineare associata, per $c_{rs}$ nel terzo spazio duale $W^*$.*

**Derivazione: Il caso naive**
La matrice $C$ si scrive nella base canonica $\{E_{11}, E_{12}, E_{21}, E_{22}\}$ dello spazio di arrivo $W$ come:
$$ C = c_{11}E_{11} + c_{12}E_{12} + c_{21}E_{21} + c_{22}E_{22} $$
Sostituendo le definizioni dei $c_{ij}$ dell'algoritmo naive in termini delle moltiplicazioni $m_r$:
$$ C = (m_1 + m_2)E_{11} + (m_3 + m_4)E_{12} + (m_5 + m_6)E_{21} + (m_7 + m_8)E_{22} $$
Raccogliendo per $m_r$:
$$ C = m_1 E_{11} + m_2 E_{11} + m_3 E_{12} + \dots $$
I pesi $w_r \in W$ della *bilinear computation* sono quindi esattamente le matrici di base. Applicando l'isomorfismo tra mappe bilineari e tensori (Prop 3.5), il tensore in $U^* \otimes V^* \otimes W$ è:
$$ \langle 2 \rangle = a_{11} \otimes b_{11} \otimes E_{11} + a_{12} \otimes b_{21} \otimes E_{11} + \dots $$
Passando alla forma trilineare in $U^* \otimes V^* \otimes W^*$, sostituiamo la base vettoriale $E_{ij}$ con la sua base duale $c_{ij}$, ottenendo il tensore classico:
$$ \langle 2 \rangle = a_{11} \otimes b_{11} \otimes c_{11} + a_{12} \otimes b_{21} \otimes c_{11} + \dots $$

**Derivazione: L'algoritmo di Strassen**
La matrice $C$ è sempre:
$$ C = c_{11} E_{11} + c_{12} E_{12} + c_{21} E_{21} + c_{22} E_{22} $$
Sostituendo le formule di Strassen per i $c_{ij}$:
$$ C = (m_1 + m_4 - m_5 + m_7) E_{11} + (m_3 + m_5) E_{12} + (m_2 + m_4) E_{21} + (m_1 - m_2 + m_3 + m_6) E_{22} $$
Raggruppiamo ora i termini per $m_r$:
$$ C = m_1(E_{11} + E_{22}) + m_2(E_{21} - E_{22}) + m_3(E_{12} + E_{22}) + m_4(E_{11} + E_{21}) + m_5(-E_{11} + E_{12}) + m_6 E_{22} + m_7 E_{11} $$
I pesi $w_r \in W$ della *bilinear computation* emergono naturalmente come le matrici che moltiplicano ogni $m_r$ (es. $w_1 = E_{11} + E_{22}$).
Applichiamo ora l'isomorfismo per ottenere il tensore in $U^* \otimes V^* \otimes W$. Sapendo che $m_1 = s_1 t_1$, con i funzionali $s_1 = a_{11}+a_{22}$ e $t_1 = b_{11}+b_{22}$, il primo addendo del tensore è:
$$ (a_{11} + a_{22}) \otimes (b_{11} + b_{22}) \otimes (E_{11} + E_{22}) $$
Di nuovo, per passare alla forma trilineare in $U^* \otimes V^* \otimes W^*$ (come richiesto per ottenere la formula del tuo testo), ci basta sostituire le matrici di base con i rispettivi elementi della base duale $c_{ij}$:
$$ \langle 2 \rangle = (a_{11} + a_{22}) \otimes (b_{11} + b_{22}) \otimes (c_{11} + c_{22}) + \dots $$
Questo chiude formalmente e rigorosamente la derivazione.

## 3. Stile, Puritas e Note Editoriali

* **Mappe vs Forme Bilineari:** Nel *todo* all'inizio chiedi lumi sull'ambiguità. In italiano e in algebra lineare, una mappa $U \times V \to W$ si chiama **applicazione bilineare** o **mappa bilineare**. Si usa il termine **forma bilineare** strettamente quando lo spazio di arrivo è il campo base ($W = \mathbb{K}$). Dato che il prodotto tra matrici restituisce una matrice, è una mappa bilineare. Quando usi la traccia $\mathrm{trace}(ABC)$, lo spazio di arrivo è $\mathbb{K}$, quindi diventa una forma trilineare. Ti consiglio di sistemare i termini di conseguenza.
* **Abuso di notazione $\langle m, n, p \rangle$:** Nel *todo* chiedi "Può andare bene?". Sì, identificare l'algoritmo (la mappa) con il suo tensore strutturale usando il simbolo $\langle m, n, p \rangle$ è una prassi standard nella teoria della complessità algebrica.
* **Monotonia (Proposizione 3.8):** Nel *todo* "non chiaro se anche l'equazione sopra garantisca monotonia". La monotonia non deriva da quell'equazione, ma da un fatto strutturale: se $n \le n'$, puoi immergere matrici $n \times n$ in matrici $n' \times n'$ riempiendole di zeri (padding). L'algoritmo per $n'$ calcolerà correttamente anche il prodotto per $n$ usando lo stesso numero di moltiplicazioni. Da qui $M(n) \le M(n')$.
* **Master Theorem:** Nel *todo* chiedi se si può usare la Proposizione 3.7 invece del Master Theorem. Sì. Il limite $\omega \le \log_{n_0} r$ è esattamente il risultato del Master Theorem applicato alla ricorrenza $M(n) = r M(n/n_0) + O(n^2)$. Derivarlo per via algebrica tramite il rango tensoriale dei prodotti di Kronecker è molto più elegante per una tesi matematica.
* **Refusi minori:**
  * "semplicficare" $\to$ "semplificare"
  * "impiegano un asintoticamente numero minore" $\to$ "impiegano asintoticamente un numero minore"
  * "costo della moltiplicazioni possa essere asintoticamente pari a quello delle moltiplicazioni." $\to$ Immagino intendessi "...pari a quello delle addizioni." (o proporzionale al numero di entrate $O(n^2)$).
  * "Dalla notazione $M_\mathbb{K}(h)$ e $\omega_\mathbb{K}$ è dovuta..." $\to$ "La notazione [...] è dovuta..."
  * "se $\exists$ tempo" (nel commento finale) $\to$ ricorda di rimuoverlo nella versione finale.
