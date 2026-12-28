# Prior work and source correspondence

## Contract and reports

[The public API](https://scikit-learn.org/stable/modules/generated/sklearn.model_selection.train_test_split.html) accepts proportions, absolute sizes and omitted sizes. It supports subsampling. The [group splitter](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2090-L2115) explicitly rounds the test share of the groups up. The general splitter leaves the rounding directions implicit. This analysis takes them from the code, then asks whether exact quotas at those directions are preserved. The exact-complement assumption excludes intentional subsampling.

A [2021 user report](https://stackoverflow.com/questions/67684768) gives a missing row at size 175270 with `.7` and `.3`. The answer traces the product rounding and recommends supplying a single size. The [replay](../experiments/reproduce.py) includes this case. The represented sum falls short of one by $2^{-54}$. Exact complementarity removes that ambiguity and still permits a loss.

[PR 757](https://github.com/scikit-learn/scikit-learn/pull/757) discusses floating and integral sizes. [Issue 4618](https://github.com/scikit-learn/scikit-learn/issues/4618) and [issue 5948](https://github.com/scikit-learn/scikit-learn/issues/5948) concern defaults and the value of intentional subsampling. [Issue 13369](https://github.com/scikit-learn/scikit-learn/issues/13369) concerns how group sizes are documented. [Issue 20256](https://github.com/scikit-learn/scikit-learn/issues/20256) concerns class representation when the total sizes are integral. Allocation within each class is a separate operation.

## Pinned paths

| Source | Role |
| --- | --- |
| [0.14.1](https://github.com/scikit-learn/scikit-learn/blob/0.14.1/sklearn/cross_validation.py#L879-L891), [0.17.1](https://github.com/scikit-learn/scikit-learn/blob/0.17.1/sklearn/cross_validation.py#L869-L881), [0.20.0](https://github.com/scikit-learn/scikit-learn/blob/0.20.0/sklearn/model_selection/_split.py#L1730-L1741) | The historical implementations evaluate the products independently. |
| [1.0](https://github.com/scikit-learn/scikit-learn/blob/1.0/sklearn/model_selection/_split.py#L2072-L2085), [1.6.1](https://github.com/scikit-learn/scikit-learn/blob/1.6.1/sklearn/model_selection/_split.py#L2455-L2468) | The helper uses ceiling and floor for float sizes. |
| [1.10.0 validation](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2424-L2496) | The fraction sum check precedes both products. Omitted sizes use subtraction. Excess and empty training raise errors. A short total is accepted. |
| [Ordered and shuffled calls](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2915-L2945) | Ordered indices stop at the computed sum. Shuffling receives the integer counts. |
| [Shuffle](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L1918-L1934), [group](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2150-L2174), [stratified](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2304-L2379) | The same count calculation governs permutation slices, distinct group indices and class allocation. |
| [Development tree](https://github.com/scikit-learn/scikit-learn/blob/d7914e80432c3d0ae44911ab67b4aeb0e3c2d391/sklearn/model_selection/_split.py#L2424-L2496) | The validation function matches the release text at the 28 December 2026 check. The diff applies in a dry run. |

The execution evidence concerns 1.10.0. The [release parameter constraints](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/model_selection/_split.py#L2752-L2770) and [registration](https://github.com/scikit-learn/scikit-learn/blob/6bc0bbcca5e0d30fec68ec4be8363e5a1a787516/sklearn/utils/_param_validation.py#L236-L245) matter for narrow types. On the pinned build `train_test_split` rejects NumPy binary16 sizes, while the direct `ShuffleSplit` path accepts them. [NumPy scalar promotion](https://numpy.org/neps/nep-0050-scalar-promotion.html) explains why a Python integer sample size can lose precision in the latter product.

## Rounding

[Goldberg (1991)](https://docs.oracle.com/cd/E19957-01/806-3568/ncg_goldberg.html) explains the spacing and tie rules used here. [Roux (2014)](https://doi.org/10.6092/issn.1972-5787/4359) studies conditions for innocuous double rounding of arithmetic operations. Here the outer operations are directed integer roundings, and their interaction depends on the two product spacings. The [proof](results.md) uses that dependence to classify the sign and locate minimal examples.

The source review covered public reports, issues and pull requests on split totals, default complements, rounding and subsampling, together with indexed formalizations and double-rounding literature. The classification is presented without a priority claim.
