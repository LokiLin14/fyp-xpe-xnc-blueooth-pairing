/* Initiator retries */

rule Initiator_Consume_Timer: 
    [
        Init_Timer_Not_Elapased(~ridi)
    ]
    -->
    [
        Init_Consumed_Timer(~ridi)
    ]

// rule Initiator_Consume_Timeout: 
//     [
//         Init_Timeout_Elapsed(~ridi)
//     ]
//     -->
//     [
//         Init_Consumed_Timer(~ridi)
//     ]

// rule Retry_Initiator_NC_User0: 
//     [
//         Init_NC_Receive_User(~rid, transcript, 'NC', ~v0, ~v1), 
//         Init_Consumed_Timer(~ridi)
//     ]
//     --[
//         Init_Retry_NC0(), 
//         Init_Retry(~rid)
//     ]->
//     [
//         Init_Idle()
//     ]

// rule Retry_Initiator_NC_User1: 
//     [
//         Init_NC_Complete(~rid, transcript, 'NC'), 
//         Init_Consumed_Timer(~ridi)
//     ]
//     --[
//         Init_Retry_NC1(), 
//         Init_Retry(~rid)
//     ]->
//     [
//         Init_Idle()
//     ]

// rule Retry_Initiator_PE0_But_Make_User_Consume_Out_OOB_first: 
//     [
//         Init_PE0_Wait_User(~rid, transcript, 'PE0', ~v0, ~v1, hash_of_transcript_v0_v1), 
//         In_OOB('User', <'Initiator', ~rid>, <'Pair', hash_of_transcript_v0_v1>), 
//         Init_Consumed_Timer(~ridi)
//     ]
//     --[
//         Init_Retry_PE0(), 
//         Init_Retry(~rid)
//     ]->
//     [
//         Init_Idle()
//     ]

rule Retry_Initiator_PE1: 
    [
        Init_Timer_Not_Elapased(~rid),
        Resp_Timer_Not_Elapased(~ridr),  
        Init_PE1_Wait_Confirm(~rid, transcript, 'PE1', ~v0, RespCommit, hash_of_transcript_v0_v1)
    ]
    --[
        Init_Retry_PE1(), 
        Init_Retry(~rid)
    ]->
    [
        Resp_Timeout_Elapsed(~ridr), 
        Init_Idle()
    ]

// restriction OnlyOneInitRetry:
//     "All rid0 rid1 #i #j. Init_Retry(rid0)@#i & Init_Retry(rid1)@#j ==> #i = #j"

// lemma Init_Retry_NC0_Executable: 
//     exists-trace "Ex #i.
//         Init_Retry_NC0() @ #i"
// 
// lemma Init_Retry_NC1_Executable: 
//     exists-trace "Ex #i.
//         Init_Retry_NC1() @ #i"
// 
// lemma Init_Retry_PE0_Executable: 
//     exists-trace "Ex #i.
//         Init_Retry_PE0() @ #i"

lemma Init_Retry_PE1_Executable: 
    exists-trace "Ex #i.
        Init_Retry_PE1() @ #i"

lemma No_Interaction_After_Init_Retry [reuse, use_induction]: 
    all-traces "
    All rid #i. Init_Retry(rid) @ #i ==> not (
        Ex #j. User_Interaction(rid) @ #j & #i < #j 
    )
    "