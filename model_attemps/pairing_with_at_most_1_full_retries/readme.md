In this folder, I'm going to try allowing a limited number of retries. I'll do this by tagging the rules
with an Init_Retry() fact and a restriction to allow only 1 retry. This should mean that we have 
at most 2 runs of the initiator. I can also do a similar thing for the responder and so the responder can 
will only have 2 retries too. 

Well, that didn't work. It maxed out my memory at 30G. Took roughly 2 minutes. Damn, I thought I had an idea there. 

Yoo, using the heuristic worked! --heuristic=S. I thought this was the default tactic though?? Lemme check. 

Tried 'I' too. It didn't work. Killed it at the 2 minute mark. 

Wait! Using the 'S' heuristic worked without the restriction. 

!! The full responder retry analysis worked if limited to one retry !! 
```
summary of summaries:

analyzed: pairing_as_authentication_XNC.spthy

  processing time: 223.34s
  
  Init_NC_Means_Is_Running (all-traces): verified (89 steps)
  Two_PE_Interactions_Implies_Timeout (all-traces): verified (4 steps)
  Timeout_Implies_Not_Success (all-traces): verified (4 steps)
  Two_PE_Interactions_Implies_Not_Success (all-traces): falsified - found trace (26 steps)
  Init_NC_Success_Implies_At_Least_NC_or_Two_PE (all-traces): verified (7 steps)
  Init_NC_Success_Implies_Authenticated (all-traces): verified (4 steps)
  Init_PE1_Success_Implies_Authenticated (all-traces): verified (152 steps)
  Init_PE0_Success_Implies_Authenticated (all-traces): verified (1263 steps)
  Init_Succes_Implies_NC_PE0_or_PE1 (all-traces): verified (5 steps)
  Initiator_Injective_Authentication (all-traces): verified (674 steps)
  Resp_NC_Means_Is_Running (all-traces): verified (692 steps)
  NC_Executable (exists-trace): verified (35 steps)
  PE0_Executable (exists-trace): verified (25 steps)
  PE1_Executable (exists-trace): verified (19 steps)
  Responder_Injective_Authentication (all-traces): verified (2230 steps)
  Two_Sided_Injective_Authentication (all-traces): verified (2 steps)
```

Now I need to add retry to the initiator too. 

Added retries to the initiator and ran out of memory. Hmm. There was also a suspicious lemma that failed on the previous verification, think i'll fix that first. 

Fixed that verification still finished so that's reassuring. 

Tried to add user retries. Ran verification and it blew up my RAM. Added  +RTS -M25G -RTS to limit the memory to 25G. It's not blowing up up computer but it's also not completing. It's been 10 minutes now. Going to kill it. Seems like this approach only scales up to one sided retries. 

Maybe I'll add retries on the initiator side and disable ther responder side. 

Tried removing the restriction and just using the 'S' heuristic. Didn't terminate. 

Ran the init retry file and found a modeling error, I forgot to check that the Timer did not elapse
```
rule Resp_Numeric_Comparison_Receive_User_Confirmation_Again: 
    [
++      Resp_Timer_Not_Elapased(~rid), 
        Resp_NC_Wait_User1(~rid, transcript, 'NC', ~v0, ~v1), 
        In_OOB('User', <'Responder', ~rid>, <'Pair', hash(<transcript, 'NC', ~v0, ~v1, '1'>)>)
    ]
```

The `Two_PE_Interactions_Implies_Timeout` was being falsified in the init retry. I suspect I stated it wrong but I decided to just delete it. I also deleted it in the responder retry file. Then I checked that both files verify correctly. 

Removing the lemmas seems to help the solver prove the authentication lemmas faster. 
Before: 
```
==============================================================================
summary of summaries:

analyzed: pairing_as_authentication_XNC.spthy

  output:          ./proofs/output.spthy
  processing time: 257.79s
  
  Init_NC_Means_Is_Running (all-traces): verified (89 steps)
  Timeout_Implies_Not_Success (all-traces): verified (4 steps)
  Two_PE_Interactions_Implies_Not_Success (all-traces): verified (278 steps)
  Init_NC_Success_Implies_At_Least_NC_or_Two_PE (all-traces): verified (7 steps)
  Init_NC_Success_Implies_Authenticated (all-traces): verified (17 steps)
  Init_PE1_Success_Implies_Authenticated (all-traces): verified (152 steps)
  Init_PE0_Success_Implies_Authenticated (all-traces): verified (1263 steps)
  Init_Succes_Implies_NC_PE0_or_PE1 (all-traces): verified (5 steps)
  Initiator_Injective_Authentication (all-traces): verified (766 steps)
  Resp_NC_Means_Is_Running (all-traces): verified (692 steps)
  NC_Executable (exists-trace): verified (35 steps)
  PE0_Executable (exists-trace): verified (25 steps)
  PE1_Executable (exists-trace): verified (19 steps)
  Responder_Injective_Authentication (all-traces): verified (2230 steps)
  Two_Sided_Injective_Authentication (all-traces): verified (2 steps)

==============================================================================
```
After: 
```
==============================================================================
summary of summaries:

analyzed: pairing_as_authentication_XNC_Init_Retry.spthy

  output:          ./proofs/output.spthy
  processing time: 117.77s
  
  NC_Executable (exists-trace): verified (32 steps)
  PE0_Executable (exists-trace): verified (17 steps)
  PE1_Executable (exists-trace): verified (21 steps)
  Initiator_Injective_Authentication (all-traces): verified (3093 steps)
  Responder_Injective_Authentication (all-traces): verified (1173 steps)
  Two_Sided_Injective_Authentication (all-traces): verified (2 steps)

==============================================================================

==============================================================================
summary of summaries:

analyzed: pairing_as_authentication_XNC.spthy

  output:          ./proofs/output.spthy
  processing time: 97.90s
  
  NC_Executable (exists-trace): verified (28 steps)
  PE0_Executable (exists-trace): verified (21 steps)
  PE1_Executable (exists-trace): verified (17 steps)
  Initiator_Injective_Authentication (all-traces): verified (1466 steps)
  Responder_Injective_Authentication (all-traces): verified (2273 steps)
  Two_Sided_Injective_Authentication (all-traces): verified (2 steps)

==============================================================================
```
