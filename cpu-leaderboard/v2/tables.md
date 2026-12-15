# Multi-scroll CPU ink leaderboard v2 - tables

## Overall (ranked by mean ROC-AUC on the two never-seen scrolls)

| # | Model | Author | Mean AUC, never-seen (0841, 1447) | Mean AUC, all 4 labelled* | Mean thin-stroke (clDice), never-seen | Mean clDice, all 4* | CPU-s / cm2 | Wall s / cm2 | Peak RAM MB | Licence |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Rectina m4 | Giovanni Pellerano (evilaliv3) | 0.897 | 0.915 | 0.701 | 0.732 | 160 | 143 | 2955 | CC BY-NC 4.0 |
| 2 | Argus V3 | ruiconte (Louis De Puyfontaine) | 0.897 | 0.919 | 0.723 | 0.751 | 133 | 96 | 2946 | MIT |
| 3 | Reader V3 | Domenico Russo (klavis223) | 0.882 | 0.908 | 0.695 | 0.725 | 146 | 111 | 2942 | MIT |
| 4 | ScribblePU | Domenico Russo (klavis223) | 0.871 | 0.896 | 0.674 | 0.704 | 165 | 125 | 2942 | MIT |
| 5 | Reader V4 | Domenico Russo (klavis223) | 0.867 | 0.897 | 0.678 | 0.702 | 152 | 126 | 2952 | MIT |

*PHerc0009B and PHerc0500P2 count with their "clean" score (only labelled pixels > 12 voxels from any training surface). CPU cost covers every scroll run, including the picture-only PHerc0306B.

## PHerc0841 (never seen in training)

ROI rows 384-3456, cols 2624-3968 at 9.366 um = 3.62 cm2; scored pixels: 354,819 ink / 1,227,738 clean background.

| Model | ROC-AUC [95% CI] | vs Reader V3 [95% CI] | PR-AUC | clDice cv | Dice cv | CPU-s / cm2 | Wall s / cm2 | Peak RAM MB |
|---|---|---|---|---|---|---|---|---|
| Rectina m4 | 0.936 [0.909, 0.960] | +0.020 [+0.006, +0.037] | 0.845 | 0.724 | 0.722 | 115 | 132 | 1993 |
| Argus V3 | 0.935 [0.906, 0.962] | +0.019 [+0.004, +0.037] | 0.839 | 0.779 | 0.696 | 98 | 53 | 1616 |
| Reader V3 | 0.916 [0.881, 0.948] | ref | 0.815 | 0.733 | 0.691 | 127 | 74 | 1933 |
| ScribblePU | 0.904 [0.866, 0.937] | -0.012 [-0.021, -0.005] | 0.796 | 0.725 | 0.668 | 115 | 81 | 1894 |
| Reader V4 | 0.901 [0.864, 0.934] | -0.015 [-0.036, +0.003] | 0.773 | 0.709 | 0.623 | 116 | 82 | 1965 |

## PHerc1447 (never seen in training)

ROI rows 2816-4416, cols 704-4416 at 8.64 um = 4.43 cm2; scored pixels: 934,503 ink / 2,902,460 clean background.

| Model | ROC-AUC [95% CI] | vs Reader V3 [95% CI] | PR-AUC | clDice cv | Dice cv | CPU-s / cm2 | Wall s / cm2 | Peak RAM MB |
|---|---|---|---|---|---|---|---|---|
| Argus V3 | 0.858 [0.816, 0.897] | +0.009 [-0.008, +0.026] | 0.742 | 0.668 | 0.616 | 148 | 103 | 2258 |
| Rectina m4 | 0.858 [0.822, 0.890] | +0.009 [-0.009, +0.026] | 0.740 | 0.678 | 0.615 | 179 | 141 | 2266 |
| Reader V3 | 0.849 [0.814, 0.886] | ref | 0.714 | 0.656 | 0.574 | 158 | 125 | 2266 |
| ScribblePU | 0.838 [0.807, 0.871] | -0.010 [-0.020, -0.001] | 0.696 | 0.622 | 0.559 | 177 | 147 | 2274 |
| Reader V4 | 0.832 [0.790, 0.872] | -0.017 [-0.042, +0.009] | 0.681 | 0.647 | 0.568 | 172 | 141 | 2255 |

## PHerc0009B (clean score: far from training surfaces)

ROI rows 4928-6592, cols 1792-4544 at 8.64 um = 3.42 cm2; scored pixels: 366,021 ink / 1,166,515 clean background. Full-labelled-area AUCs (including the 55% near training) are in the last column.

| Model | ROC-AUC [95% CI] | vs Reader V3 [95% CI] | PR-AUC | clDice cv | Dice cv | CPU-s / cm2 | Wall s / cm2 | Peak RAM MB | AUC incl. near-training |
|---|---|---|---|---|---|---|---|---|---|
| Rectina m4 | 0.966 [0.948, 0.981] | +0.005 [-0.000, +0.010] | 0.894 | 0.846 | 0.795 | 201 | 208 | 2955 | 0.952 |
| Argus V3 | 0.966 [0.948, 0.981] | +0.004 [-0.001, +0.009] | 0.876 | 0.843 | 0.799 | 167 | 134 | 2946 | 0.952 |
| Reader V3 | 0.962 [0.943, 0.978] | ref | 0.867 | 0.834 | 0.788 | 194 | 180 | 2942 | 0.948 |
| Reader V4 | 0.960 [0.939, 0.977] | -0.002 [-0.011, +0.006] | 0.884 | 0.781 | 0.801 | 195 | 186 | 2952 | 0.947 |
| ScribblePU | 0.956 [0.937, 0.972] | -0.006 [-0.011, -0.001] | 0.869 | 0.826 | 0.796 | 258 | 150 | 2942 | 0.945 |

## PHerc0500P2 (clean score: far from training surfaces)

ROI rows 1920-5184, cols 64-2560 at 9.362 um = 7.14 cm2; scored pixels: 509,465 ink / 1,806,209 clean background. Full-labelled-area AUCs (including the 8% near training) are in the last column.

| Model | ROC-AUC [95% CI] | vs Reader V3 [95% CI] | PR-AUC | clDice cv | Dice cv | CPU-s / cm2 | Wall s / cm2 | Peak RAM MB | AUC incl. near-training |
|---|---|---|---|---|---|---|---|---|---|
| Argus V3 | 0.915 [0.889, 0.937] | +0.010 [-0.002, +0.022] | 0.784 | 0.713 | 0.652 | 121 | 90 | 1588 | 0.918 |
| Reader V3 | 0.905 [0.874, 0.932] | ref | 0.776 | 0.676 | 0.641 | 109 | 73 | 2111 | 0.908 |
| Rectina m4 | 0.898 [0.860, 0.929] | -0.007 [-0.033, +0.013] | 0.783 | 0.679 | 0.636 | 134 | 105 | 1996 | 0.902 |
| Reader V4 | 0.895 [0.867, 0.920] | -0.010 [-0.023, +0.003] | 0.758 | 0.671 | 0.628 | 126 | 105 | 1985 | 0.898 |
| ScribblePU | 0.885 [0.849, 0.915] | -0.021 [-0.033, -0.010] | 0.743 | 0.641 | 0.609 | 130 | 106 | 2019 | 0.889 |

## PHerc0306B (pictures only, no public labels)

| Model | CPU-s / cm2 | Wall s / cm2 | Peak RAM MB |
|---|---|---|---|
| Argus V3 | 141 | 105 | 2551 |
| Rectina m4 | 195 | 175 | 2564 |
| Reader V3 | 181 | 146 | 2553 |
| Reader V4 | 176 | 140 | 2551 |
| ScribblePU | 189 | 161 | 2538 |
