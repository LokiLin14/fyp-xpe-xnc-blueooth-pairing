Continuing from maybe if i move the retry rules before, 

Here, I'm trying to swap the PAKE functionality to the ideal functionality where both sides have some password and they want to prove to each other that their messages are the same the only way an attack could subvert this if they also know the password

unfortunately, even without the retries its exploding my RAM (which didn't happen with the PAKE i think), yea bruh, with PAKE verification finishes in 3 seconds, genuninely why !?!?!?!?!? manually proving it by skipping all the K expansions finishes quite quickly though  

i have an even simpler idea though, instead of using the commit messages to ensure the responder knows the secret, we can instead just send it over
the secret pake derived key, this means that the receiver of the number also relies on the fact that the number is kept secret but it will maybe help 
in verification? 

oh! it turns out the problem was that i was using the heuristic=S which somehow messes up the proving ??? ohh!

```

rule Attacker_Knows_Resp_Password: 
    [
        Resp_Password_Proof_End(~ridr, password, message), 
        In(password)
    ]
    --> 
    [
        Resp_Password_Proof_End(~ridr, password, message)
    ]
```
i accidentally had the attacker knows password consume the end not the begin so the solver was infinitely expanding the end trace

nevermind! the ideal functionality now verifies very quickly, probably don't need to use the simplified file anymore then!

okay, i tried running the verification on the pake swapped for ideal functionality allowing 1 retry for each initiator and responder and it seems like it's not going to terminate, i gave it a good 30 minutes before killing it

i tried running it with full retries and ran it on the big cluster for 24 hours with 500Gib of ram, it didn't manage to finish 

Final files: 
1. pairing_as_authentication_XNC_Init_Resp_Retry_With_Pake.spthy - removed retry (baseline test)
2. pairing_as_authentication_XNC_Init_Resp_Retry_With_Ideal.spthy - PAKE swapped for ideal functionalityl