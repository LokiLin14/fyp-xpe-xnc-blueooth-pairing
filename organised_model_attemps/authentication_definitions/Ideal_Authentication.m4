rule Both_Parties_Know_Password: 
    [
        Init_Authentication_Begin(~ridi, password, message), 
        Resp_Authentication_Begin(~ridr, password, message)
    ]
    --> 
    [
        Init_Authentication_End(~ridi, password, message), 
        Resp_Authentication_End(~ridr, password, message)
    ]

rule Attacker_Knows_Init_Password: 
    [
        Init_Authentication_Begin(~ridi, password, message), 
        In(password)
    ]
    -->
    [
        Init_Authentication_End(~ridi, password, message)
    ]

rule Attacker_Knows_Resp_Password: 
    [
        Resp_Authentication_Begin(~ridr, password, message), 
        In(password)
    ]
    --> 
    [
        Resp_Authentication_End(~ridr, password, message)
    ]