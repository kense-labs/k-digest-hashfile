---- MODULE Contract ----
\* sync: ac0e7db8275a4e4b43f58a6f79f9b792c491689d
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ac0e7db
\* anchor accepted: verification/model.k:5@ac0e7db
\* anchor post: verification/model.k:5@ac0e7db
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {15,17}
Observed == {15,17}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ac0e7db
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
