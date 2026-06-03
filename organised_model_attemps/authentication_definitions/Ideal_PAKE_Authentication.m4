
functions: compute_generator/1, hash/1

rule PAKE_Init_Active_Attack_Success: 
    [
        PAKE_Init_Begin(password), 
        In(password), 
        In(attacker_key)
    ]
    --[
        PAKE_Init_Success(password, attacker_key)
    ]->
    [
        PAKE_Init_Success(password, attacker_key)
    ]

rule PAKE_Resp_Active_Attack_Success: 
    [
        PAKE_Resp_Begin(password), 
        In(password), 
        In(attacker_key)
    ]
    --[
        PAKE_Resp_Success(password, attacker_key)
    ]->
    [
        PAKE_Resp_Success(password, attacker_key)    
    ]

rule PAKE_Init_Active_Attack_Failure: 
    [
        PAKE_Init_Begin(password), 
        In(attacker_password), 
        In(attacker_key),
        Fr(key)
    ]
    --[
        Neq(password, attacker_password), 
        PAKE_Init_Success(password, key)
    ]->
    [
        PAKE_Init_Success(password, key)
    ]

rule PAKE_Resp_Active_Attack_Failure: 
    [
        PAKE_Resp_Begin(password), 
        In(attacker_password), 
        In(attacker_key),
        Fr(key)
    ]
    --[
        Neq(password, attacker_password), 
        PAKE_Resp_Success(password, key)
    ]->
    [
        PAKE_Resp_Success(password, key)    
    ]

rule PAKE_Equal_Password: 
    [
        PAKE_Init_Begin(password), 
        PAKE_Resp_Begin(password),
        Fr(shared_key)
    ]
    --[
        PAKE_Init_Success(password, shared_key),
        PAKE_Resp_Success(password, shared_key)
    ]-> 
    [
        PAKE_Init_Success(password, shared_key), 
        PAKE_Resp_Success(password, shared_key)
    ]

rule PAKE_Unequal_Passwords: 
    [
        PAKE_Init_Begin(init_password), 
        PAKE_Resp_Begin(resp_password),
        Fr(init_key),
        Fr(resp_key)
    ]
    --[
        Neq(init_password, resp_password), 
        PAKE_Init_Success(init_password, init_key), 
        PAKE_Resp_Success(resp_password, resp_key)
    ]-> 
    [
        PAKE_Init_Success(init_password, init_key), 
        PAKE_Resp_Success(resp_password, resp_key)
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