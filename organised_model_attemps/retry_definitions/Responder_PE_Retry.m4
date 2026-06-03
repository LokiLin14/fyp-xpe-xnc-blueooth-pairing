/* Responder retries */

rule Responder_Consume_Timer: 
    [
        Resp_Timer_Not_Elapased(~ridi)
    ]
    -->
    [
        Resp_Consumed_Timer(~ridi)
    ]

// rule Responder_Consume_Timeout: 
//     [
//         Resp_Timeout_Elapsed(~ridi)
//     ]
//     -->
//     [
//         Resp_Consumed_Timer(~ridi)
//     ]

// rule Retry_Responder_NC_User0: 
//     [
//         Resp_NC_Receive_User(~rid, transcript, 'NC', ~v0, ~v1), 
//         Resp_Consumed_Timer(~ridi)
//     ]
//     --[
//         Resp_Retry_NC0(),
//         Resp_Retry(~rid) 
//     ]->
//     [
//         Resp_Idle()
//     ]

// rule Retry_Responder_NC_User1: 
//     [
//         Resp_NC_Complete(~rid, transcript, 'NC'), 
//         Resp_Consumed_Timer(~ridi)
//     ]
//     --[
//         Resp_Retry_NC1(), 
//         Resp_Retry(~rid)
//     ]->
//     [
//         Resp_Idle()
//     ]

rule Retry_Responder_PE0: 
    [
        Init_Timer_Not_Elapased(~ridi),
        Resp_Timer_Not_Elapased(~rid),  
        Resp_PE0_Wait_Confirm(~rid, transcript, 'PE0', ~v1, InitCommit, hash_of_transcript_v0_v1)
    ]
    --[
        Resp_Retry_PE0(),
        Resp_Retry(~rid)
    ]->
    [
        Init_Timeout_Elapsed(~ridi), 
        Resp_Idle()
    ]

// rule Retry_Responder_PE1_But_Make_User_Consume_Out_OOB_first: 
//     [
//         Resp_PE1_Wait_User(~rid, transcript, 'PE1', ~v0, ~v1, hash_of_transcript_v0_v1),
//         In_OOB('User', <'Responder', ~rid>, <'Pair', hash_of_transcript_v0_v1>),
//         Resp_Consumed_Timer(~ridi)
//     ]
//     --[
//         Resp_Retry_PE1(), 
//         Resp_Retry(~rid)
//     ]->
//     [
//         Resp_Idle()
//     ]

// restriction OnlyOneRespRetry:
//     "All rid0 rid1 #i #j. Resp_Retry(rid0)@#i & Resp_Retry(rid1)@#j ==> #i = #j"

// lemma Resp_Retry_NC0_Executable: 
//     exists-trace "Ex #i.
//         Resp_Retry_NC0() @ #i"
// 
// lemma Resp_Retry_NC1_Executable: 
//     exists-trace "Ex #i.
//         Resp_Retry_NC1() @ #i"

lemma Resp_Retry_PE0_Executable: 
    exists-trace "Ex #i.
        Resp_Retry_PE0() @ #i"

// lemma Resp_Retry_PE1_Executable: 
//     exists-trace "Ex #i.
//         Resp_Retry_PE1() @ #i"

lemma No_Interaction_After_Resp_Retry [reuse, use_induction]: 
    "
    All rid #i. Resp_Retry(rid) @ #i ==> not (
        Ex #j. User_Interaction(rid) @ #j & #i < #j 
    )
    "