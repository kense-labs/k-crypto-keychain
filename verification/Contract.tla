---- MODULE Contract ----
\* sync: 53a40b9aa6e2f7c781db0e1d6e586be8196e4cc3
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@53a40b9
\* anchor accepted: verification/model.k:5@53a40b9
\* anchor post: verification/model.k:5@53a40b9
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {15}
Observed == {15}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@53a40b9
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
