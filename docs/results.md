# Results and proof map

## Formal claims

The [specification](../SplitRounding/Defs.lean) uses integer products in units of $1/D$, with $D=2^{s+1}$. It treats inputs $a/D$ and $b/D$ with $a,b>0$ and $a+b=D$. Write $q=\lfloor an/D\rfloor$, $t=2(D-(an\bmod D))$, and let $g,j$ denote the spacings in those units at $an,bn$. For each positive numerator $z$, the spacing is $2^{\max(0,\lfloor\log_2 z\rfloor-s)}$. The model rounds to nearest with ties to an even significand. Products already exact at finer spacing need no change.

For $1\le n\le 2^s$ and no exponent clipping, the pre-validation counts are

$$
U=q+\mathbf1_{g\ge t},\qquad V=n-q-\mathbf1_{j\ge t}.
$$

| Manuscript result | Lean declaration | Interpretation |
| --- | --- | --- |
| Unique allocation | `exact_quotas` | For any positive denominator the exact inequalities specify the unique complementary allocation. |
| Even boundary | `even_cell` | Strict comparison on either side of an even grid point leaves both midpoint ties at the boundary. |
| Boundary shifts | `decomposition` | The opposite directed roundings share the same threshold. |
| Classification | `classification`, `direction`, `quota_criterion` | Loss iff $g<t\le j$, excess iff $j<t\le g$. The smaller product has no larger spacing. The quotas require $t>\max(g,j)$. |
| An infinite family | `six_rows` | For $p=2m+5$, take training numerator $(D-2)/3$ or $(5D-4)/6$. |
| Least binary64 size | `minimal_binary64` | At smaller sizes, a positive training count forces coverage. The proof reduces the full input range to a finite boundary test. |
| Percentage inputs | `percentages` | Exact integer representations of the binary64 literals give the stated omissions and excesses. |
| Guarded correction | `guarded_repair` | Coverage always holds for complementary inputs under the bound. Both quotas hold precisely for $t>\min(g,j)$. |

[Derivation](../SplitRounding/Quotas.lean) · [Families and finite check](../SplitRounding/Families.lean) · [Axiom transcript](results/lean.txt) · [Manuscript](paper/main.pdf)

## Reading the experiments

The [public outputs](results/reproduce.txt) include the raw products, exact quotas and counts returned before and after applying the diff. In the synthetic ordered series, only the last value differs from a zero forecast. The held-out mean squared error rises from zero to $10000/118$ when the final row is included. In the grouped construction the omitted group can have arbitrary multiplicity because the split precedes expansion to rows. The chosen seed illustrates exposure. It gives no estimate of the probability of that group in real data.

The [grid experiment](../experiments/regression.py) considers integer percentages from 1 through 99 and all sizes from 100 through 10,000. Each pair of percentages is converted independently. Among requests still exactly complementary in binary64, the [record](results/regression.txt) gives 0.0211% omissions and 0.1362% excesses. A further 1.476% cross both boundaries. These already have the right total. Computing the smaller training fraction by subtracting a test fraction of at least one half from one gives an omission rate of 1.004% on that separate grid. Both rates depend on the input distributions.

The script evaluates the source arithmetic on the grids, checks the spacing formula on every exact pair and exercises the actual validator on every discrepancy. The seeded trials concentrate around integer boundaries. They include large populations without allocating the arrays. Their error frequencies are deliberately enriched.

## Limits of the remedy

The guard checks exact equality by multiplying integer ratios. It preserves noncomplementary inputs, including intentional omissions, and keeps the original result for an already covered split. At `n=20` the `.35` and `.65` pair still produces `(7, 13)`. Strict binary quotas give `(6, 14)`. Passing integer counts from the [rational reference](../experiments/reproduce.py) selects the desired policy explicitly.

The release applies nonempty-training and stratification constraints in addition to the count calculation. They still apply. The correction requires finite products reaching the guard and Python or NumPy floating scalars. Direct `ShuffleSplit` calls with `float16` halves can lose 16 rows at `n=32784` through conversion of the sample size. This example lies beyond the exact-size bound and serves as a control on the scope of the one-row theorem. The guarded recomputation covers it, but cannot recover if multiplication overflows before the check.
