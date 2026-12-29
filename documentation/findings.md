# Findings from the supplied datasets

## OECD occupational capability gaps (879 O*NET-SOC occupations)
- Mean total AI Capability Gap Index: **3.64**. Lower values indicate a closer match between current AI capability and the occupation's measured requirements.
- **241 of 879** occupations have a total gap below 2.
- Lowest mean gaps by SOC major group: Office and Administrative Support (**0.75**), Production (**1.75**), Food Preparation and Serving (**2.39**).
- Highest mean gaps: Community and Social Service (**6.37**), Legal (**5.85**), Educational Instruction and Library (**5.80**).

## ILO GenAI occupation research scores (427 ISCO-08 occupations)
- **51 of 427 (11.9%)** occupations fall in exposure Gradient 3 or 4.
- Among clerical support occupations in the supplied file, **20 of 29** fall in Gradient 3 or 4.
- Task scores: 3,219 predicted and 46 reconciled with experts. This distinction matters when interpreting precision.

## Statistical comparisons
- Kruskal-Wallis across 22 OECD SOC major groups: H=425.94, p=3.92e-77, epsilon-squared=0.473.
- Kruskal-Wallis across 9 ILO ISCO major groups: H=265.36, p=9.50e-53, epsilon-squared=0.616.
- These tests indicate differences in distributions across groups; they do not establish causation.

## K-Means profiles
The retained three-cluster solution groups occupations by standardised nine-domain capability-gap profiles:
- Close to current AI capability: **324** occupations.
- Mainly physical and sensorimotor gaps: **222** occupations.
- Mainly cognitive and social gaps: **333** occupations.

The k=2 solution has the highest silhouette score among k=2..8 (**0.411**); k=3 scores **0.352**. Three clusters are retained because they provide more interpretable physical-versus-cognitive/social profiles. Resampling stability for k=3 has mean adjusted Rand index **0.949** (minimum **0.869**) across 30 runs. This is an exploratory segmentation, not a forecast.

## ILOSTAT employment extract
- 2,592 non-missing employment observations across 125 reporting areas and 12 distinct years (2009–2026). Values are in thousands.
- Status flags include 40 `Unreliable` and 167 `Break in series`; 2,385 rows have blank status. The dashboard's Total Employment measure excludes explicitly unreliable observations.
- The extract is label-only, so country and exposure identifiers are preserved labels, not official codes. Latest year differs by area; cross-area comparisons are not same-year comparisons.

## Interpretation and analytical priorities (not official recommendations)
1. Clerical and administrative tasks merit attention for workflow redesign, verification, exception handling and AI-tool oversight.
2. Finance and analyst roles with higher task exposure may benefit from stronger judgement, communication and verification skills.
3. Occupations with larger cognitive/social gaps may see assistance on selected tasks rather than wholesale role replacement.
4. Physical and sensorimotor gaps suggest software AI capability should not be conflated with robotics capability.

**Exposure is not job loss.** Adoption, task redesign, regulation and organisational decisions shape employment outcomes.
