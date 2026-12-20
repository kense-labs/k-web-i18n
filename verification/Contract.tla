---- MODULE Contract ----
\* sync: 8349edc84a737beea4ea00cb1dc41239780550e4
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@8349edc
\* anchor accepted: verification/model.k:5@8349edc
\* anchor post: verification/model.k:5@8349edc
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,4,6,8,10}
Observed == {2,4,6,8,10}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@8349edc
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
