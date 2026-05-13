# Abstracting 10 commitment rounds as 1 produces invalid attacks

These two examples illustrate why modelling the 10 round commitments scheme as 1 round produces wrong attacks. 

The problem is that during the first round, the initiator device commits and reveals the passkey before it verifies that the 
other device also knows the passkey. Therefore, the attacker can use the initiator to get the passkey and 
then use the passkey to finish the run with the responder device. 

If we add a second round, the adversary can no longer do this as the responder verifies that the adversary knows
part of the passkey before they reveal the second part. Therefore the authentication scheme is "secure". 

However, the scheme is not truly secure. In reality, each part of the passkey is 1 bit so the adversary can take a guess
and they'll have a 1/2 chance of succeeding for each round. Thus, the specification notes that this 20-round commitment
scheme does not take full advantage of the 10 bits of entropy in the passkey and allows the attacker to succeed 1 / 2^9 times
as the attacker can get the first bit for free. 

A better solution would be to use a PAKE scheme which reveals only that the password is not equal if the adversary does not 
already know the password. Moreover, a PAKE scheme requires only 1 round trip compared to the 20 round trips that commitment uses. 

That said commitment is as efficient as PAKE (and perhaps conceptually simpler) if one just wants the responder to prove to 
the initiator that they know the secret. This is the case for PE entry where the initiator displays the number. The responder
needs to prove that they know the password for the initiator to continue the protocol. 