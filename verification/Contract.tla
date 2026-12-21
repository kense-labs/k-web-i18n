---- MODULE Contract ----
\* sync: bc5f1b0dda419301b392160a8c44947ac207f59f
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@bc5f1b0
\* anchor accepted: verification/model.k:5@bc5f1b0
\* anchor post: verification/model.k:5@bc5f1b0
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,4,6,8,10}
Observed == {2,4,6,8,10}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@bc5f1b0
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
