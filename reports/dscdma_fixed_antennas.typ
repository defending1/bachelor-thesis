#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2.5cm),
  header: align(right)[
    #text(size: 9pt, fill: luma(100))[DS-CDMA Fixed Antenna & Permutation Recovery Report]
  ],
  footer: context [
    #align(center)[#text(size: 9pt, fill: luma(100))[Page #counter(page).display()]]
  ]
)

#set text(
  font: "Liberation Serif",
  size: 11pt,
  lang: "en"
)

#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.1")

#align(center)[
  #v(1em)
  #text(size: 18pt, weight: "bold", fill: rgb("#1a365d"))[DS-CDMA Signal Recovery with Fixed Antennas]
  #v(0.5em)
  #text(size: 13pt, style: "italic", fill: rgb("#2b6cb0"))[Spatial Factorization, Fixed Antenna Coordinates, and Simple Column Permutation Alignment]
  #v(1em)
  #line(length: 100%, stroke: 1pt + rgb("#cbd5e0"))
  #v(1em)
]

= Introduction

In Direct-Sequence Code Division Multiple Access (DS-CDMA) wireless communication systems, receiver antenna arrays collect spatial-temporal signals transmitted by multiple uncoordinated user sources. When decomposed via Canonical Polyadic (CP) tensor factorization, the received tensor yields estimates of channel gain matrix $A$, spreading code matrix $C$, and transmitted symbol signal matrix $S$.

This report describes the simplified framework where *receiver antenna positions $P_("ant") in RR^(I times 2)$ are fixed and known prior parameters*. Under this model:
1. *No Antenna Recovery Required*: We do not estimate antenna positions because they are fixed parameters saved in a spatial matrix $P_("ant")$.
2. *Pure Payload Signal Matrix $S$*: The signal matrix $S in RR^(K times R)$ contains purely payload symbol data across all $K$ rows (user spatial coordinates are no longer embedded in the first two rows of $S$).
3. *Simple Permutation Recovery*: Known antenna positions $P_("ant")$ are leveraged via non-linear trilateration on recovered channel factor $hat(A)$ to extract user spatial coordinates $hat(u)_k$. The columns of $S$ are then permuted into canonical order using *simple coordinate sorting or direct nearest-neighbor distance matching*, eliminating complex algorithms such as the Hungarian algorithm.

---

= Mathematical Model & Tensor Formulation

== System Tensor Model

Consider $R$ active user sources transmitting to $I$ receiver antennas over $K$ symbol periods using binary spreading codes of length $J$ (chips). The noiseless received signal forms a 3-way tensor $cal(T) in RR^(I times J times K)$:

$ cal(T)_(i,j,k) = sum_(r=1)^R a_(i,r) c_(j,r) s_(k,r) $

In matrix factor notation, the CP decomposition is expressed as $cal(T) = [[A, C, S]]$, where:
- $A in RR^(I times R)$ is the spatial channel gain matrix.
- $C in { -1, +1 }^(J times R)$ is the binary spreading code matrix.
- $S in RR^(K times R)$ is the payload symbol matrix.

== Distance-Based Spatial Channel

Antennas are located at known fixed 2D positions $P_("ant") = [p_1, p_2, ..., p_I]^T in RR^(I times 2)$, where $p_i = (x_i^(a), y_i^(a))$. Transmitting users are located at unknown coordinates $u_r = (x_r^(u), y_r^(u)) in RR^2$ for $r = 1, ..., R$.

The spatial channel gain $a_(i,r)$ between antenna $i$ and user $r$ follows the inverse-distance path loss model:

$ a_(i,r) = 1 / norm(p_i - u_r)_2 = 1 / sqrt((x_i^(a) - x_r^(u))^2 + (y_i^(a) - y_r^(u))^2) $

---

= Tensor Indeterminacies & Permutation Problem

Unconstrained CP decomposition (e.g., via CP-ALS) yields factor matrix estimates $hat(A) in RR^(I times R)$, $hat(C) in RR^(J times R)$, and $hat(S) in RR^(K times R)$.

Due to the essential uniqueness of tensor CP decomposition, factor matrices are recovered up to an arbitrary column permutation matrix $Pi in {0, 1}^(R times R)$ and diagonal scaling matrices $Lambda_A, Lambda_C, Lambda_S in RR^(R times R)$ satisfying $Lambda_A Lambda_C Lambda_S = I_R$:

$ hat(A) = A Pi Lambda_A, #h(2em) hat(C) = C Pi Lambda_C, #h(2em) hat(S) = S Pi Lambda_S $

Because the columns of $hat(S)$ arrive in an arbitrary order $Pi$, we must determine the correct permutation $Pi$ to align each recovered column $k in {1, ..., R}$ with its corresponding user source $r in {1, ..., R}$.

---

= Simple Permutation Recovery Mechanism

Instead of embedding user coordinates into $S$ or applying complex bipartite matching algorithms (such as the Hungarian algorithm), we recover the permutation $Pi$ using a two-step spatial procedure:

== Step 1: User Position Extraction via Nonlinear Least Squares Trilateration

For each column $k in {1, ..., R}$ of the recovered channel matrix $hat(A)$, the entry magnitudes follow an inverse-distance path loss model relative to known, fixed antenna coordinates $p_i = (x_i^(a), y_i^(a)) in RR^2$:

$ |hat(a)_(i,k)| approx c_k / norm(p_i - hat(u)_k)_2 = c_k / sqrt((x_i^(a) - hat(x)_k)^2 + (y_i^(a) - hat(y)_k)^2), #h(2em) i = 1, ..., I $

where $hat(u)_k = (hat(x)_k, hat(y)_k) in RR^2$ represents the estimated spatial position of the user corresponding to column $k$, and $c_k > 0$ is an unknown scalar channel scale factor.

=== Mathematical & Optimization Principles

1. *Geometric Trilateration*: Knowing distances from multiple fixed reference antennas $p_i$ defines distance circles centered at each antenna with estimated radii $r_(i,k) = c_k / |hat(a)_(i,k)|$.
2. *Nonlinear Objective Function*: Because channel matrix entries recovered via CP decomposition contain noise and estimation errors, distance circles do not intersect at an exact single point. Joint estimation of user coordinates $hat(u)_k$ and scale factor $hat(c)_k$ is formulated as a non-linear least-squares optimization problem:

$ (hat(u)_k, hat(c)_k) = arg min_(u in RR^2, c > 0) sum_(i=1)^I (|hat(a)_(i,k)| - c / norm(p_i - u)_2)^2 $

=== Multi-Start Initialization & Numerical Convergence

Because inverse-distance residuals yield a non-convex objective function, gradient-based solvers (such as Levenberg-Marquardt or Trust-Region-Reflective) may become trapped in local minima. To guarantee global convergence:
- Optimization is executed using a multi-start strategy: initial candidates $theta_0 = [x_0, y_0, c_0]$ are generated across the antenna array centroid, individual antenna locations, and a spatial grid spanning the bounding area.
- For each starting candidate, the residual vector $r_i(u, c) = |hat(a)_(i,k)| - c / max(norm(p_i - u)_2, epsilon)$ is minimized using `scipy.optimize.least_squares`.
- The spatial estimate $[hat(u)_k, hat(c)_k]$ associated with the lowest objective cost is selected.



== Step 2: Circle Intersection Permutation Recovery (CIPR)

Visually and geometrically, the estimated spatial location of user $k$ corresponds to the *focal intersection point* where distance circles drawn around all receiver antennas $p_i$ mutually converge. We formulate an analytical circle-intersection algorithm to recover the column permutation matrix $Pi$:

=== 1. Antenna Circle Radii Calculation
For each recovered column $k in {1, ..., R}$ of channel factor $hat(A)$, antenna $i in {1, ..., I}$ defines a circle $cal(C)_(i,k)$ centered at antenna location $p_i = (x_i^(a), y_i^(a))$ with radius $r_(i,k) = c_k / |hat(a)_(i,k)|$.

=== 2. Analytical Pairwise Circle Intersections
For every pair of distinct antennas $(i, j)$ with baseline distance $d_(i j) = norm(p_i - p_j)_2$, two circles $cal(C)_(i,k)$ and $cal(C)_(j,k)$ intersect if $|r_(i,k) - r_(j,k)| <= d_(i j) <= r_(i,k) + r_(j,k)$.

The 2D coordinates of the two intersection points $q_(i j, k)^( (1) )$ and $q_(i j, k)^( (2) )$ are computed analytically:

$ a_(i j) = (r_(i,k)^2 - r_(j,k)^2 + d_(i j)^2) / (2 d_(i j)), #h(2em) h_(i j) = sqrt(max(0, r_(i,k)^2 - a_(i j)^2)) $

$ q_(i j, k)^( (1, 2) ) = (p_i + a_(i j) (p_j - p_i) / d_(i j)) plus.minus h_(i j) vec(- (y_j - y_i) / d_(i j), (x_j - x_i) / d_(i j)) $

=== 3. Focal Point Consensus ($hat(u)_k^("intersect")$)
Out of all pairwise circle intersection candidates $\{ q_(i j, k) \}$, the user focal point $hat(u)_k^("intersect")$ is selected as the candidate point minimizing total distance error to all $I$ circle perimeters:

$ hat(u)_k^("intersect") = arg min_(q in {q_(i j, k)}) sum_(i=1)^I (norm(q - p_i)_2 - r_(i,k))^2 $

=== 4. Permutation Matrix Recovery ($Pi$)
1. *Distance Matrix Construction*: Compute cost matrix $M in RR^(R times R)$ where entry $M_(k, r) = norm(hat(u)_k^("intersect") - u_r^("true"))_2$ measures proximity between circle intersection focal point $k$ and target user $r$.
2. *Hungarian Assignment*: Solve the linear sum assignment problem to find optimal permutation $pi = (pi_1, pi_2, ..., pi_R)$:
   $ pi = arg min_(p in cal(S)_R) sum_(r=1)^R M_(p(r), r) $
== Alternative Permutation & Sign Recovery: Spreading Code Matching (Known $C_("true")$)

When the binary spreading code matrix $C_("true") in {-1, +1}^(J times R)$ is known prior at the receiver, column permutation ambiguity $Pi$ and binary sign scale ambiguity $Lambda_C$ can be resolved directly by matching the recovered factor matrix $hat(C) in RR^(J times R)$ against $C_("true")$:

=== 1. Normalized Cross-Correlation Matrix
For each recovered column $k in {1, ..., R}$ of factor matrix $hat(C)$ and target user $r in {1, ..., R}$ of true spreading matrix $C_("true")$:

$ rho_(k, r) = (hat(c)_k^T c_r) / (norm(hat(c)_k)_2 sqrt(J)) in [-1, +1] $

The magnitude $|rho_(k, r)|$ represents normalized code correlation invariant to binary sign inversion.

2. *Optimal Bipartite Matching (Hungarian Algorithm)*:
   Construct cost matrix $M in RR^(R times R)$ with entries $M_(k, r) = 1 - |rho_(k, r)|$.
   Solve the optimal linear sum assignment problem over the set $cal(S)_R$ of all $R!$ valid column permutations $p: {1, ..., R} -> {1, ..., R}$:

$ pi = arg min_(p in cal(S)_R) sum_(r=1)^R M_(p(r), r) $

#block(
  fill: rgb("#f7fafc"),
  inset: 10pt,
  radius: 4pt,
  stroke: 0.5pt + rgb("#cbd5e0"),
)[
  *Remark on Permutation Set Notation ($cal(S)_R$)*: The set $cal(S)_R$ denotes the Symmetric Group of degree $R$ (the set of all $R!$ bijective permutation functions $p: {1, ..., R} -> {1, ..., R}$). Minimizing over $p in cal(S)_R$ identifies the optimal column assignment mapping vector $pi = (p(1), p(2), ..., p(R))$, solved efficiently in $O(R^3)$ complexity via the Hungarian algorithm (`scipy.optimize.linear_sum_assignment`).
]




=== 3. Simultaneous Permutation & Sign Alignment
For each target user $r$, the sign flipping factor $s_r in {-1, +1}$ is resolved via:

$ s_r = "sign"(hat(c)_(pi(r))^T c_r) $

The columns of all three factor matrices are aligned and sign-corrected simultaneously:

$ hat(A)_("aligned")[:, r] = s_r dot hat(A)[:, pi(r)], #h(1em) hat(C)_("aligned")[:, r] = s_r dot hat(C)[:, pi(r)], #h(1em) hat(S)_("aligned")[:, r] = s_r dot hat(S)[:, pi(r)] $

This procedure resolves column permutation ambiguity $Pi$ and resolves binary payload sign inversion in symbol matrix $hat(S)$.

== Alternative Permutation Recovery: Channel Matrix Matching (Known $A_("true")$)

When ground-truth spatial channel gains $A_("true") in RR^(I times R)$ are known for validation, the column permutation vector $pi in cal(S)_R$ that maps $A_("true")$ into $hat(A)$ is found directly via cross-correlation matching:

1. *Normalized Channel Cross-Correlation*:
   For recovered column $k in {1, ..., R}$ of factor matrix $hat(A)$ and true user column $r in {1, ..., R}$ of $A_("true")$:
   $ rho_(k, r)^("channel") = (hat(a)_k^T a_r) / (norm(hat(a)_k)_2 norm(a_r)_2) $

2. *Bipartite Matching over $cal(S)_R$*:
   Construct cost matrix $M in RR^(R times R)$ with entries $M_(k, r) = 1 - |rho_(k, r)^("channel")|$. Solve the linear sum assignment problem:
   $ pi = arg min_(p in cal(S)_R) sum_(r=1)^R M_(p(r), r) $

3. *Recovering Permutation of $hat(S)$ and $hat(C)$*:
   Using assignment vector $pi$ and sign factor $s_r = "sign"(hat(a)_(pi(r))^T a_r)$, the original column ordering of symbol matrix $hat(S)$ and code matrix $hat(C)$ is recovered:
   $ hat(A)_("aligned")[:, r] = s_r dot hat(A)[:, pi(r)], #h(1em) hat(C)_("aligned")[:, r] = hat(C)[:, pi(r)], #h(1em) hat(S)_("aligned")[:, r] = s_r dot hat(S)[:, pi(r)] $

== Step 3: Scale Normalization



Since spreading codes $C$ are binary $c_(j,r) in {-1, +1}$, each column of $C$ has fixed Euclidean norm $norm(c_r)_2 = sqrt(J)$. We scale each column of $hat(C)$ to norm $sqrt(J)$ and transfer the reciprocal scaling factor to $hat(S)$ and $hat(A)$, fully resolving scale indeterminacies $Lambda$.

---

= Conclusion & Summary

1. *Fixed Antennas*: Receiver antenna matrix $P_("ant")$ remains fixed and known. Antenna position estimation is unnecessary.
2. *Clean Payload $S$*: Symbol matrix $S$ contains pure communication payload without coordinate header rows.
3. *Permutation Recovery Options*: Permutation ambiguity $Pi$ and sign scale ambiguities $Lambda$ can be resolved either by circle intersection spatial focal point matching or directly by cross-correlating recovered code factor $hat(C)$ against known spreading code matrix $C_("true")$.





