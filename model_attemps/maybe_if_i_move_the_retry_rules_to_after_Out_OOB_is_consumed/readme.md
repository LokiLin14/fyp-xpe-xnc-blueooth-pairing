I had a shower thought that maybe the reason Tamarin is having such a hard time
is because after a retry, there are still some lingering Out_OOB facts hanging around

There are a couple ways around this, such as 
1. using a restriction to disallow user interactions with sessions that have restarted, 
2. having the restart rules consume facts from after the IN_OOB happens, this approach probably needs some helper lemmas to tell Tamarin that this means no In_OOB can occur from the Out_OOB of previous sessions? 

I ran it on Morris's school's giant 500Gib RAM cluster and it found some attacks, turns out the model was incorrect and allowed for the responder device to interact with the initiator device after the restart happened even with the restriction in place, right now i am moving the restrictions to only happen after the In_OOB is consumed

I disabled the retry limit and reran it with 400Gib of RAM limit and it didn't manage to finish after 24 hours

