changequote({, }) dnl Change m4 quotes to curly braces

theory NC_PE
begin

functions: commit/1, hash/1

restriction Equality:
    "All x y #i. Eq(x,y) @ i ==> x = y"

/* Secure channel */
rule send_and_receive_OOB:
	[Out_OOB(sender, receiver, m)]
	--[]-> [In_OOB(sender, receiver, m)]

/* Authentication definition */ 
include(AUTH_FILE)

/* Devices */
rule Init: 
    [ ] --[ OnlyOneInit() ]-> [ Init_Idle(), Resp_Idle() ]

restriction OnlyOneInit:
    "All #i #j. OnlyOneInit()@#i & OnlyOneInit()@#j ==> #i = #j"

/* Stage 0 */
rule Init_Start_Run: 
    [
        Init_Idle(), 
        In(<transcript, methods>), 
        Fr(~rid) 
    ]
    --[
        Init_Running(~rid, transcript, methods)
    ]-> 
    [
        Init_Starting_Run(~rid, transcript, methods), 
        Init_Timer_Not_Elapased(~rid)
    ]

rule Resp_Start_Run: 
    [
        Resp_Idle(), 
        In(<transcript, methods>), 
        Fr(~rid)
    ]
    --[
        Resp_Running(~rid, transcript, methods)
    ]-> 
    [
        Resp_Starting_Run(~rid, transcript, methods), 
        Resp_Timer_Not_Elapased(~rid)
    ]

rule Init_Send_Commit: 
    [
        Init_Starting_Run(~rid, transcript, methods), 
        Fr(~v0)
    ]
    --> 
    [
        Out(commit(~v0)), 
        Init_Wait_Nonce(~rid, transcript, methods, ~v0)
    ]

rule Resp_Send_Commit: 
    [
        Resp_Starting_Run(~rid, transcript, methods), 
        In(InitCommit), 
        Fr(~v1)
    ]
    --> 
    [
        Out(commit(~v1)), 
        Resp_Stage0_End(~rid, transcript, methods, ~v1, InitCommit)
    ]

rule Init_Receive_Commit: 
    [
        Init_Wait_Nonce(~rid, transcript, methods, ~v0),
        In(RespCommit) 
    ]
    --> 
    [
        Init_Stage0_End(~rid, transcript, methods, ~v0, RespCommit) 
    ]

/* Stage 1 */

/* Case: Numeric Comparison  */

rule Init_Numeric_Comparison_Send_Nonce: 
    [
        Init_Stage0_End(~rid, transcript, 'NC', ~v0, RespCommit) 
    ]
    --> 
    [
        Out(~v0), 
        Init_NC_Wait_Nonce(~rid, transcript, 'NC', ~v0, RespCommit)
    ]

rule Resp_Numeric_Comparison_Send_Nonce: 
    [
        Resp_Stage0_End(~rid, transcript, 'NC', ~v1, InitCommit),
        In(~v0)
    ] 
    --[
        Eq(commit(~v0), InitCommit)
    ]-> 
    [
        Out(~v1), 
        Out_OOB(<'Responder', ~rid>, 'User', <'Display', hash(<transcript, 'NC', ~v0, ~v1, '0'>)>), 
        Resp_NC_Wait_User(~rid, transcript, 'NC', ~v0, ~v1)
    ]

rule Init_Numeric_Comparison_Receive_Nonce: 
    [
        Init_NC_Wait_Nonce(~rid, transcript, 'NC', ~v0, RespCommit),
        In(~v1)
    ]
    --[
        Eq(commit(~v1), RespCommit)
    ]->
    [
        Out_OOB(<'Initiator', ~rid>, 'User', <'Display', hash(<transcript, 'NC', ~v0, ~v1, '0'>)>), 
        Init_NC_Wait_User(~rid, transcript, 'NC', ~v0, ~v1)
    ]

rule Init_Numeric_Comparison_Receive_User_Confirmation:
    [
        Init_NC_Wait_User(~rid, transcript, 'NC', ~v0, ~v1),
        In_OOB('User', <'Initiator', ~rid>, <'Pair', hash(<transcript, 'NC', ~v0, ~v1, '0'>)>)
    ]
    -->
    [
        Init_NC_Receive_User(~rid, transcript, 'NC', ~v0, ~v1)
    ]

rule Init_Numeric_Comparison_Send_User_Confirmation1: 
    [
        Init_NC_Receive_User(~rid, transcript, 'NC', ~v0, ~v1)
    ]
    --> 
    [
        Init_NC_Wait_User1(~rid, transcript, 'NC', ~v0, ~v1), 
        Out_OOB(<'Initiator', ~rid>, 'User', <'Display', hash(<transcript, 'NC', ~v0, ~v1, '1'>)>)
    ]

rule Resp_Numeric_Comparison_Receive_User_Confirmation:
    [
        Resp_NC_Wait_User(~rid, transcript, 'NC', ~v0, ~v1),
        In_OOB('User', <'Responder', ~rid>, <'Pair', hash(<transcript, 'NC', ~v0, ~v1, '0'>)>)
    ]
    -->
    [
        Resp_NC_Receive_User(~rid, transcript, 'NC', ~v0, ~v1)
    ]

rule Resp_Numeric_Comparison_Send_User_Confirmation1: 
    [
        Resp_NC_Receive_User(~rid, transcript, 'NC', ~v0, ~v1)
    ]
    --> 
    [
        Resp_NC_Wait_User1(~rid, transcript, 'NC', ~v0, ~v1), 
        Out_OOB(<'Responder', ~rid>, 'User', <'Display', hash(<transcript, 'NC', ~v0, ~v1, '1'>)>)
    ]

rule Init_Numeric_Comparison_Receive_User_Confirmation_Again: 
    [
        Init_NC_Wait_User1(~rid, transcript, 'NC', ~v0, ~v1), 
        In_OOB('User', <'Initiator', ~rid>, <'Pair', hash(<transcript, 'NC', ~v0, ~v1, '1'>)>)
    ]
    -->
    [
        Init_NC_Complete(~rid, transcript, 'NC')
    ]

rule Init_Numeric_Comparison_Check_Timer: 
    [
        Init_Timer_Not_Elapased(~rid), 
        Init_NC_Complete(~rid, transcript, 'NC')
    ]
    --[
        Init_Success(~rid, transcript, 'NC')
    ]->
    []

rule Resp_Numeric_Comparison_Receive_User_Confirmation_Again: 
    [
        Resp_Timer_Not_Elapased(~rid), 
        Resp_NC_Wait_User1(~rid, transcript, 'NC', ~v0, ~v1), 
        In_OOB('User', <'Responder', ~rid>, <'Pair', hash(<transcript, 'NC', ~v0, ~v1, '1'>)>)
    ]
    --[
        Resp_Success(~rid, transcript, 'NC')
    ]->
    [
        Resp_NC_Complete(~rid, transcript, 'NC')
    ]

/* Case Init PE Display & Resp PE Entry */

rule Resp_PE0_Decommit: 
    [
        Resp_Stage0_End(~rid, transcript, 'PE0', ~v1, InitCommit)
    ]
    --> 
    [
        Out(~v1), 
        Out_OOB(<'Responder', ~rid>, 'User', 'Numpad'), 
        Resp_PE0_Awaiting_Passkey(~rid, transcript, 'PE0', ~v1, InitCommit)
    ]

rule Init_PE0_Receive_Nonce: 
    let 
        hash_of_transcript_v0_v1 = hash(<transcript, 'PE0', ~v0, ~v1>)
    in 
    [
        Init_Stage0_End(~rid, transcript, 'PE0', ~v0, RespCommit),
        In(~v1)
    ]
    --[
        Eq(commit(~v1), RespCommit)
    ]->
    [
        Out_OOB(<'Initiator', ~rid>, 'User', <'Display', hash_of_transcript_v0_v1>), 
        Init_PE0_Wait_User(~rid, transcript, 'PE0', ~v0, ~v1, hash_of_transcript_v0_v1), 
        Init_Authentication_Begin(~rid, hash_of_transcript_v0_v1, <transcript, 'PE0'>)
    ]

rule Resp_PE0_Start_Auth: 
    [
        Resp_PE0_Awaiting_Passkey(~rid, transcript, 'PE0', ~v1, InitCommit), 
        In_OOB('User', <'Responder', ~rid>, <'Entry', hash_of_transcript_v0_v1>)
    ]
    -->
    [
        Resp_PE0_Wait_Confirm(~rid, transcript, 'PE0', ~v1, InitCommit, hash_of_transcript_v0_v1), 
        Resp_Authentication_Begin(~rid, hash_of_transcript_v0_v1, <transcript, 'PE0'>)
    ]

// Specific authenntication stage inserted here

rule Init_PE0_Finish: 
    [
        Init_PE0_Wait_User(~rid, transcript, 'PE0', ~v0, ~v1, hash_of_transcript_v0_v1), 
        Init_Authentication_End(~rid, hash_of_transcript_v0_v1, <transcript, 'PE0'>) 
    ]
    --[
        Init_Success(~rid, transcript, 'PE0')
    ]->
    [
        Out(~v0)
    ]

rule Resp_PE0_Finish: 
    [
        Resp_PE0_Wait_Confirm(~rid, transcript, 'PE0', ~v1, InitCommit, hash_of_transcript_v0_v1),  
        Resp_Authentication_End(~rid, hash_of_transcript_v0_v1, <transcript, 'PE0'>), 
        In(~v0)
    ]
    --[
        Eq(commit(~v0), InitCommit), 
        Eq(hash_of_transcript_v0_v1, hash(<transcript, 'PE0', ~v0, ~v1>)), 
        Resp_Success(~rid, transcript, 'PE0')
    ]-> 
    []

/* Case Init PE Entry & Resp PE Display */

rule Init_PE1_Decommit: 
    [
        Init_Stage0_End(~rid, transcript, 'PE1', ~v0, RespCommit)
    ]
    --> 
    [
        Out(~v0), 
        Out_OOB(<'Initiator', ~rid>, 'User', 'Numpad'), 
        Init_PE1_Awaiting_Passkey(~rid, transcript, 'PE1', ~v0, RespCommit)
    ]

rule Resp_PE1_Receive_Nonce: 
    let 
        hash_of_transcript_v0_v1 = hash(<transcript, 'PE1', ~v0, ~v1>)
    in 
    [
        Resp_Stage0_End(~rid, transcript, 'PE1', ~v1, InitCommit),
        In(~v0)
    ]
    --[
        Eq(commit(~v0), InitCommit)
    ]->
    [
        Out_OOB(<'Responder', ~rid>, 'User', <'Display', hash_of_transcript_v0_v1>),
        Resp_PE1_Wait_User(~rid, transcript, 'PE1', ~v0, ~v1, hash_of_transcript_v0_v1), 
        Init_Authentication_Begin(~rid, hash_of_transcript_v0_v1, <transcript, 'PE1'>) // Run authentication from the initiator side as the responder sends the okay message
    ]

rule Init_PE1_Receive_User_And_Start_PAKE: 
    [
        Init_PE1_Awaiting_Passkey(~rid, transcript, 'PE1', ~v0, RespCommit), 
        In_OOB('User', <'Initiator', ~rid>, <'Entry', hash_of_transcript_v0_v1>)
    ]
    --> 
    [
        Init_PE1_Wait_Confirm(~rid, transcript, 'PE1', ~v0, RespCommit, hash_of_transcript_v0_v1), 
        Resp_Authentication_Begin(~rid, hash_of_transcript_v0_v1, <transcript, 'PE1'>)
    ]

// PAKE happens here in the protocol

rule Resp_PE1_Finish: 
    [
        Resp_PE1_Wait_User(~rid, transcript, 'PE1', ~v0, ~v1, hash_of_transcript_v0_v1), 
        Init_Authentication_End(~rid, hash_of_transcript_v0_v1, <transcript, 'PE1'>)
    ]
    --[
        Resp_Success(~rid, transcript, 'PE1')
    ]->
    [
        Out(~v1)
    ]

rule Init_PE1_Finish: 
    [
        Init_PE1_Wait_Confirm(~rid, transcript, 'PE1', ~v0, RespCommit, hash_of_transcript_v0_v1), 
        Resp_Authentication_End(~rid, hash_of_transcript_v0_v1, <transcript, 'PE1'>), 
        In(~v1)
    ]
    --[
        Eq(commit(~v1), RespCommit), 
        Eq(hash_of_transcript_v0_v1, hash(<transcript, 'PE1', ~v0, ~v1>)), 
        Init_Success(~rid, transcript, 'PE1')
    ]-> 
    []

/* User */
rule User_NC [color=#9AFF9A]:
    [
        In_OOB(<'Initiator', ~ridi>, 'User', <'Display', num>), 
        In_OOB(<'Responder', ~ridr>, 'User', <'Display', num>)
    ] 
    --[
        User_NC_Interaction(~ridi, ~ridr), 
        User_Interaction(~ridi), 
        User_Interaction(~ridr)
    ]-> 
    [
        Out_OOB('User', <'Initiator', ~ridi>, <'Pair', num>), 
        Out_OOB('User', <'Responder', ~ridr>, <'Pair', num>)
    ]

rule User_PE_InitToResp [color=#9AFF9A]: 
    [
        In_OOB(<'Initiator', ~ridi>, 'User', <'Display', num>), 
        In_OOB(<'Responder', ~ridr>, 'User', 'Numpad') 
    ] 
    --[
        User_PE_InitToResp_Interaction(~ridi, ~ridr), 
        User_Interaction(~ridi), 
        User_Interaction(~ridr)
    ]->
    [
        Out_OOB('User', <'Initiator', ~ridi>, <'Pair', num>), 
        Out_OOB('User', <'Responder', ~ridr>, <'Entry', num>)
    ]

rule User_PE_RespToInit [color=#9AFF9A]: 
    [
        In_OOB(<'Initiator', ~ridi>, 'User', 'Numpad'),
        In_OOB(<'Responder', ~ridr>, 'User', <'Display', num>)
    ] 
    --[
        User_PE_RespToInit_Interaction(~ridi, ~ridr), 
        User_Interaction(~ridi), 
        User_Interaction(~ridr)
    ]->
    [
        Out_OOB('User', <'Initiator', ~ridi>, <'Entry', num>), 
        Out_OOB('User', <'Responder', ~ridr>, <'Pair', num>)
    ]

// Initiator to responder authentication

/* All methods are executable */    
lemma NC_Executable: 
    exists-trace "Ex transcript ridi ridr #i1 #i2 #i3 #i4.
        Init_Running(ridi, transcript, 'NC') @ i1 & 
        Resp_Running(ridr, transcript, 'NC') @ i2 & 
        Init_Success(ridi, transcript, 'NC') @ i3 & 
        Resp_Success(ridr, transcript, 'NC') @ i4"

lemma PE0_Executable: 
    exists-trace "Ex transcript ridi ridr #i1 #i2 #i3 #i4. 
        Init_Running(ridi, transcript, 'PE0') @ i1 & 
        Resp_Running(ridr, transcript, 'PE0') @ i2 & 
        Init_Success(ridi, transcript, 'PE0') @ i3 & 
        Resp_Success(ridr, transcript, 'PE0') @ i4"

lemma PE1_Executable: 
    exists-trace "Ex transcript ridi ridr #i1 #i2 #i3 #i4. 
        Init_Running(ridi, transcript, 'PE1') @ i1 & 
        Resp_Running(ridr, transcript, 'PE1') @ i2 & 
        Init_Success(ridi, transcript, 'PE1') @ i3 & 
        Resp_Success(ridr, transcript, 'PE1') @ i4"

/* Retry definition - placed near the end because lemmas referencing facts must go after the fact is declared or the lsp highlights it as an error*/ 
include(RETRY_FILE)

/* We can now check that authentication holds, if one device finishes than the other device ran with some transcript */

lemma Initiator_Injective_Authentication [reuse]: 
    all-traces "
        All ridi transcript method #i. Init_Success(ridi, transcript, method) @ #i
        ==>
        (Ex ridr #j. Resp_Running(ridr, transcript, method) @ #j & #j < #i)
    "
    
lemma Responder_Injective_Authentication [reuse]: 
    all-traces "
        All ridr transcript method #i. Resp_Success(ridr, transcript, method) @ #i
        ==>
        (Ex ridi #j. Init_Running(ridi, transcript, method) @ #j & #j < #i)
    "

/* We can also state the weaker lemma that asks if the adversary can break both the initiator and the responder in the same execution */
lemma Two_Sided_Injective_Authentication: 
    all-traces "
        All ridi ridr transcript0 transcript1 method0 method1 #i0 #i1. 
            Init_Success(ridi, transcript0, method0) @ #i0 & 
            Resp_Success(ridr, transcript1, method1) @ #i1
        ==>
            (Ex rid #j. Resp_Running(rid, transcript0, method0) @ #j & #j < #i0) | 
            (Ex rid #j. Init_Running(rid, transcript1, method1) @ #j & #j < #i1)
    "

end