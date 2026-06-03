builtins: diffie-hellman

restriction Inequality:
    "All x #i. Neq(x,x) @ #i ==> F"

functions: compute_generator/1, hash/1

rule PAKE_Init_Send: 
    [
        PAKE_Init_Begin(password), 
        Fr(~v0)
    ]
    -->
    [
        Out(compute_generator(password)^~v0), 
        PAKE_Init_Await_Response(password, ~v0)
    ]

rule PAKE_Resp_Send: 
    let shared_key = expv0^~v1
    in 
    [
        PAKE_Resp_Begin(password), 
        Fr(~v1), 
        In(expv0)
    ]
    --[
        Neq(expv0, DH_neutral), 
        PAKE_Resp_Success(password, shared_key)
    ]->
    [
        Out(compute_generator(password)^~v1), 
        PAKE_Resp_Success(password, shared_key)
    ]

rule PAKE_Init_Finish: 
    let shared_key = expv1^~v0
    in
    [
        PAKE_Init_Await_Response(password, ~v0), 
        In(expv1)
    ]
    --[
        Neq(expv1, DH_neutral), 
        PAKE_Init_Success(password, shared_key)
    ]-> 
    [
        PAKE_Init_Success(password, shared_key)
    ]

rule Init_Do_PAKE: 
    [
        Init_Authentication_Begin(~ridi, password, message)
    ]
    --> 
    [
        PAKE_Init_Begin(password), 
        Init_Authentication_Wait_PAKE(~ridi, password, message)
    ]

rule Resp_Do_PAKE: 
    [
        Resp_Authentication_Begin(~ridr, password, message)
    ]
    --> 
    [
        PAKE_Resp_Begin(password), 
        Resp_Authentication_Wait_PAKE(~ridr, password, message)
    ]

rule Init_Get_PAKE: 
    [
        Init_Authentication_Wait_PAKE(~ridi, password, message), 
        PAKE_Init_Success(password, shared_key)
    ]
    --> 
    [
        Init_Authentication_Wait_Confirmation(~ridi, password, message, shared_key)
    ]

rule Resp_Get_PAKE:     
    [
        Resp_Authentication_Wait_PAKE(~ridr, password, message), 
        PAKE_Resp_Success(password, shared_key)
    ]
    --> 
    [
        Out(hash(<message, password, shared_key>)), 
        Resp_Authentication_End(~ridr, password, message)
    ]

rule Init_Receive_Confirmation: 
    [
        Init_Authentication_Wait_Confirmation(~ridi, password, message, shared_key), 
        In(hash(<message, password, shared_key>))
    ]
    --> 
    [
        Init_Authentication_End(~ridi, password, message)
    ]