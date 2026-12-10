# 09.12.2026 Experiments



## RCT

-  assignment into two groups
- but: selection bias
  - random assignment
- Average Treatment Effect (ATE) via Dummy in Regression



Internal Validity: good design?

- Partial Compliance: complement 
- Attrition: drop out
- Wawthorne and John: Behavior Change

External Validity

- Limited Time
- Specificity
- GE effect



## DiD

exploit quasi-natural experiment (policy change)

- after vs before + treated vs untreated

![](../../_images/2026-12-09_15-52-32.png)

Requirements

- Parallel Trends
- no other changes
- similar groups

## RDD

exploit arbitrary cutoff in programs

![screenshot 2026-12-09 at 15.57.12](../../_images/2026-12-09_15-57-43.png)

REquirements 

- units cant control which side of the cutoff
- no sorting / manipulation

= local random experiment
$$
Y_i = a + d D_i+f(X_i-c)+e
$$

- d = jump at cutoff
- f = function of the running of a variable
- Window = around cutoff (show different in paper)







