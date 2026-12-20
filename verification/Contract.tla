---- MODULE Contract ----
\* sync: 2fdd14b89de87e57a7d8014cad56ff7930eca926
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@2fdd14b
\* anchor accepted: verification/model.k:5@2fdd14b
\* anchor post: verification/model.k:5@2fdd14b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {15}
Observed == {15}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@2fdd14b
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
