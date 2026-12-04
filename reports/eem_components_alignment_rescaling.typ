#set page(
  paper: "a4",
  margin: (x: 2cm, y: 2.2cm),
  header: align(right)[
    #text(size: 8.5pt, fill: rgb("#4a5568"))[EEM Spectroscopy Tensor Experiment -- Component Alignment & Rescaling]
  ],
  footer: context [
    #line(length: 100%, stroke: 0.5pt + rgb("#e2e8f0"))
    #v(3pt)
    #align(center)[#text(size: 8.5pt, fill: rgb("#718096"))[Page #counter(page).display() of #counter(page).final().at(0)]]
  ]
)

#set text(
  font: "Liberation Serif",
  size: 10.5pt,
  lang: "en"
)

#set par(justify: true, leading: 0.6em)
#set heading(numbering: "1.1")

#align(center)[
  #v(0.5em)
  #text(size: 17pt, weight: "bold", fill: rgb("#1a365d"))[Component Alignment and Rescaling in EEM Tensor Experiment]
  #v(0.4em)
  #text(size: 11pt, style: "italic", fill: rgb("#2b6cb0"))[Technical Report on Permutation Recovery, Cosine Matching, and Peak Rescaling in Non-Negative CP Tensor Decomposition]
  #v(0.8em)
  #line(length: 100%, stroke: 1pt + rgb("#cbd5e0"))
  #v(0.6em)
]

= 1. Intuitive Explanation (The "Blind Taste Tester" Analogy)

Before diving into the math, it helps to understand *why* we need alignment and rescaling using a simple analogy.

Imagine you have 18 different smoothies (the *samples*), and each is made from a secret mix of 3 ingredients (the *fluorophores*: Phe, Trp-Gly, Val-Tyr-Val). You know the exact recipe (the *ground truth reference*).

You give these 18 smoothies to a "blind taste tester" (the *CP Algorithm*). The tester is incredibly good and manages to identify 3 distinct flavor profiles and exactly how much of each flavor is in each smoothie. However, the tester has two limitations:

1. *Permutation Indeterminacy (The Naming Problem)*: The tester hands you back the results labeled "Flavor 1", "Flavor 2", and "Flavor 3", sorted simply by which flavor was strongest overall. They don't know the real names of the ingredients. 
   - *The Fix (Alignment)*: You compare the pattern of "Flavor 1" across the 18 smoothies with your recipe book. If "Flavor 1" goes up and down in the exact same smoothies where you added "Phe", you conclude "Flavor 1 = Phe". We do this using "Cosine Similarity" (pattern matching).

2. *Scaling Indeterminacy (The Units Problem)*: The tester scores the amount of each flavor on an arbitrary scale from 0.0 to 1.0. But your recipe book measures ingredients in physical units (micro-moles, $10^{-6}$ M). 
   - *The Fix (Rescaling)*: You find the smoothie with the absolute highest amount of "Phe" in your recipe (say, 6 micro-moles). You look at the tester's score for that same smoothie (say, 0.2). You then stretch *all* of the tester's "Phe" scores by a factor (6 / 0.2) so that the maximum score perfectly hits the 6 micro-moles mark. Now, the tester's numbers match your physical units, and you can plot them side-by-side.

#v(1em)

= 2. Introduction and Problem Context

In fluorescence spectroscopy, an *Excitation-Emission Matrix (EEM)* records fluorescence intensity across a grid of excitation ($lambda_("ex")$) and emission ($lambda_("em")$) wavelengths for a given chemical sample. When multiple samples containing mixtures of $R$ distinct fluorophores are measured, the collected dataset forms a third-order tensor:

$ cal(X) in bb(R)_+^(N times J times K) $

where:
- *Mode 1* ($N = 18$): Chemical mixture samples ($i = 1, dots, N$).
- *Mode 2* ($J = 251$): Emission wavelengths ($lambda_("em") in [275, 525]\ "nm"$, $j = 1, dots, J$).
- *Mode 3* ($K = 21$): Excitation wavelengths ($lambda_("ex") in [220, 300]\ "nm"$, $k = 1, dots, K$).

According to Beer-Lambert and Parker's laws, fluorescence intensity is trilinear. Hence, the tensor $cal(X)$ is modeled via a rank-$R$ *Non-Negative Canonical Polyadic (CP / PARAFAC)* decomposition:

$ cal(X)_(i,j,k) approx sum_(r=1)^R lambda_r A_(i,r) B_(j,r) C_(k,r) quad <==> quad cal(X) approx [| bold(lambda); bold(A), bold(B), bold(C) |] $

where $bold(A) in bb(R)_+^(N times R)$ contains sample loadings (concentrations), $bold(B) in bb(R)_+^(J times R)$ represents emission spectral profiles, $bold(C) in bb(R)_+^(K times R)$ represents excitation spectral profiles, and $bold(lambda) in bb(R)_+^R$ contains component weight scaling factors.

== The Two Indeterminacies of CP Decomposition

While CP decomposition guarantees essential uniqueness under Kruskal's condition, it inherently possesses two mathematical symmetries (indeterminacies):
1. *Permutation Indeterminacy*: The components $r = 1, dots, R$ can be ordered in any arbitrary sequence. Optimization algorithms (such as CP-ALS) extract factor columns without knowledge of physical compound identity.
2. *Scaling Indeterminacy*: For any scalars $alpha_r, beta_r, gamma_r > 0$ with $alpha_r beta_r gamma_r = 1$, scaling $bold(A)_(::,r) <- alpha_r bold(A)_(::,r)$, $bold(B)_(::,r) <- beta_r bold(B)_(::,r)$, and $bold(C)_(::,r) <- gamma_r bold(C)_(::,r)$ leaves the reconstructed tensor unchanged.

To meaningfully compare the estimated concentration profiles $bold(A)$ with the true ground-truth concentrations $bold(M) in bb(R)_+^(N times 3)$ of known fluorophores (*Phenylalanine*, *Tryptophan-Glycine*, *Valine-Tyrosine-Valine*), we must systematically solve both indeterminacies.

#v(0.5em)

= 3. Factor Normalization & Weight Absorption

Before alignment, raw CP factor matrices returned by algorithms (e.g. `fit_cp_with_restarts`) undergo standard $l_2$ column normalization:

$ d_(m, r) = ||bold(F)_("::", r)^((m))||_2, quad m in {1, 2, 3}, \; r in {1, dots, R} $
$ bold(hat(F))_("::", r)^((m)) = (bold(F)_("::", r)^((m))) / d_(m, r), quad lambda_r <- lambda_r · product_(m=1)^3 d_(m, r) $

After transferring all component magnitude to the weight vector $bold(lambda)$, the components are sorted in descending order of weight $lambda_r$. Let $pi$ be the sorting permutation. The resulting normalized factor matrices are $bold(hat(A)), bold(hat(B)), bold(hat(C))$.

#v(0.5em)

= 4. Component Alignment via Cosine Similarity (`align_components`)

Because the component sorting is driven purely by signal weight $lambda_r$, column $j$ of $bold(hat(A))$ does not necessarily correspond to column $j$ of the reference concentration matrix $bold(M)$. 

== Mathematical Formulation

Let $bold(hat(A)) in bb(R)_+^(N times R)$ be the unit-normalized factor matrix for Mode 1, and let $bold(M) in bb(R)_+^(N times M_("ref"))$ be the reference concentration matrix ($M_("ref") = 3$).

1. *Reference Normalization*:
   First, each reference column is normalized to unit $l_2$ norm:
   $ bold(hat(M))_(::, k) = (bold(M)_(::, k)) / (||bold(M)_(::, k)||_2), quad k = 1, dots, M_("ref") $

2. *Cosine Similarity Matrix*:
   For each computed CP component $j in {1, dots, R}$, compute the absolute cosine similarity with all reference chemical columns $k in {1, dots, M_("ref")}$:
   $ S(j, k) = | bold(hat(A))_(::, j)^top bold(hat(M))_(::, k) | $

3. *Optimal Matching Rule*:
   Find the reference compound index $k^*(j)$ that yields maximum similarity:
   $ k^*(j) = arg max_(k in {1, dots, M_("ref")}) S(j, k) $

4. *Matched Reference Construction*:
   Construct the aligned reference matrix $bold(M)_("matched") in bb(R)_+^(N times R)$ by ordering the original reference columns according to $k^*(j)$:
   $ bold(M)_("matched")[:, j] = bold(M)[:, k^*(j)], quad forall j = 1, dots, R $

== Python Implementation in `alignment.py`

The function `align_components` implemented in `experiments/utils/cp/alignment.py` executes this matching logic:

#block(
  fill: rgb("#f8fafc"),
  inset: 10pt,
  radius: 4pt,
  stroke: 0.5pt + rgb("#cbd5e0"),
  [
```python
import numpy as np

def align_components(norm_A: np.ndarray, norm_mixtures: np.ndarray) -> np.ndarray:
    """
    For each computed component column in norm_A, find the best matching reference column
    in norm_mixtures (maximizing absolute cosine similarity).
    """
    n_comp = norm_A.shape[1]
    n_mixtures = norm_mixtures.shape[1]
    matched_mixtures = np.zeros_like(norm_A)
    for j in range(n_comp):
        similarities = [
            np.abs(np.dot(norm_A[:, j], norm_mixtures[:, k]))
            for k in range(n_mixtures)
        ]
        best_k = int(np.argmax(similarities))
        matched_mixtures[:, j] = norm_mixtures[:, best_k]
    return matched_mixtures
```
  ]
)

#v(0.5em)

= 5. Peak Rescaling for Visual Comparison

Even after alignment, direct graphical comparison between $bold(hat(A))_(::, j)$ and $bold(M)_("matched")[:, j]$ presents a scale mismatch:
- $bold(hat(A))_(::, j)$ is unit-$l_2$-normalized, so its elements are dimensionless values around $~ 0.1 - 0.3$.
- Ground truth mixture concentrations $bold(M)$ are molar concentrations around $10^(-6)\ "M"$ (ranging from $0$ to $6 times 10^(-6)\ "M"$).
- CP decomposition identifies concentration profiles up to an arbitrary multiplicative scalar.

== Rescaling Strategy in `viz_eem_cp.py`

To present publication-quality side-by-side bar plots, `viz_eem_cp.py` calibrates both estimated and true loadings onto a common micro-molar scale ($10^(-6)$):

1. *Reference Peak Scale*:
   For component $j$, determine the peak reference concentration in micro-molar units:
   $ "scale"_j = max_(i) (bold(M)_("matched")[i, j]) times 10^6 $
   $ "scaled_mixtures"[:, j] = bold(M)_("matched")[:, j] times 10^6 $

2. *Estimated Factor Scaling*:
   Normalize $bold(hat(A))_(::, j)$ by its own maximum peak value and multiply by $"scale"_j$:
   $ "max_a"_j = max_(i) (bold(hat(A))[i, j]) $
   $ "scaled_A"[:, j] = (bold(hat(A))_(::, j)) / ("max_a"_j) times "scale"_j $

== Mathematical Equivalence & Geometric Interpretation

Notice that under this transformation:
$ max_(i) ("scaled_A"[i, j]) = "scale"_j = max_(i) ("scaled_mixtures"[i, j]) $

This guarantees that:
- Both the computed profile `scaled_A` and the true concentration `scaled_mixtures` share the exact same peak height on the vertical axis.
- The relative sample-to-sample concentration variations across samples $1$ to $18$ can be directly visually audited.
- Differences between computed bars and true bars directly reflect relative concentration fitting errors rather than uncalibrated scaling offsets.

#v(0.5em)

= 6. Complete Workflow and Visualization Pipeline

The complete pipeline executed by `visualize_eem_cp()` in `experiments/tensor_data_eem/plots/viz_eem_cp.py` is summarized below:

#block(
  fill: rgb("#f7fafc"),
  inset: 10pt,
  radius: 4pt,
  stroke: 0.5pt + rgb("#e2e8f0"),
  [
    *Pipeline Summary:*
    1. *Fit CP Model*: Run non-negative CP-ALS with restarts ($R=3$, `tol=1e-4`) on tensor $cal(X) in bb(R)^(18 times 251 times 21)$.
    2. *Normalize & Sort*: Normalize $bold(A), bold(B), bold(C)$ to unit $l_2$ norm; absorb norms into weights $bold(lambda)$; sort components by descending $lambda_r$.
    3. *Align Reference*: Call `align_components(norm_A, norm_mixtures)` to pair each sorted CP column $j$ with its closest matching chemical compound (*Phe*, *Trp-Gly*, *Val-Tyr-Val*).
    4. *Rescale Loadings*: Scale `scaled_A` and `scaled_mixtures` so peak values match $max_i (M_(i,j)) times 10^6$.
    5. *Render Graphics*: Generate $3 times 3$ subplot matrix (Samples vs Emission vs Excitation) saved to `eem_model.pdf` and `eem_model.png`.
  ]
)

#v(1em)

#block(
  fill: rgb("#ebf8ff"),
  inset: 12pt,
  radius: 4pt,
  stroke: 0.5pt + rgb("#3182ce"),
  [
    #text(weight: "bold", fill: rgb("#2b6cb0"))[Key Takeaway:] \
    Without cosine alignment (`align_components`), component permutations from CP decomposition would misalign fluorophore identities with ground-truth reference data. Without peak rescaling (`scale_j`), unit-normalized factor vectors could not be meaningfully visually compared against physical molar concentrations on shared bar chart axes.
  ]
)
