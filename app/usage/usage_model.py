from app.db import connect_db, db_close
from app import celery


def usage_data_func():
    print('in modal usage_data_func')
    con=connect_db()
    cur = con.cursor()
    sql='SELECT id, student_live, student_usage, alumni_live, alumni_usage, staff_live, staff_usage, to_char(recorded_at,\'HH:MI\') FROM usage where recorded_at<now() order by recorded_at desc limit 7 ;'
    cur.execute(sql)
    data=cur.fetchall()
    payload=[]
    
    for tuple in data:
        payload.append({ "id": tuple[0], "student_live": tuple[1], "student_usage": tuple[2], "alumni_live": tuple[3], "alumni_usage": tuple[4], "staff_live": tuple[5], "staff_usage": tuple[6], "recorded_at": tuple[7] })
    db_close(cur,con)
    if len(payload)!=0:
        return payload
    else: return None

#function runned by celery beat every 5 min
@celery.task()
def usage_update_func():
    print('in modal usage_update_func runned by Beat')
    con=connect_db()
    cur = con.cursor()
    sql='with ins1 as (select user_live.user_id as user_id,coalesce(user_live.created_at::timestamp, NOW()) as created , coalesce(user_live.updated_at::timestamp, NOW()) as updated, people.role from user_live join people on user_live.user_id=people.id where (user_live.created_at between (now()::timestamp) AND (now()::timestamp - interval \'300 second\' ) ) OR (user_live.updated_at between (now()::timestamp) AND (now()::timestamp - interval \'300 second\' ) ) OR (user_live.created_at < (now()::timestamp ) AND (user_live.updated_at is null OR user_live.updated_at >(now()::timestamp - interval \'300 second\' )))) Select ins1.role, count(*) ,sum(EXTRACT(EPOCH FROM(ins1.updated - ins1.created))/(60*60)) as usage, now() as time from ins1 group by role'
    cur.execute(sql)
    data=cur.fetchall()
    usage={
        'staff_live': None,
        'staff_usage': None,
        'alumni_live': None,
        'alumni_usage': None,
        'student_live': None,
        'student_usage': None,
        'recorded_at': None
    }
    for tuple in data:
        if tuple[0]==2:
            usage['staff_live']=tuple[1]
            usage['staff_usage']=tuple[2]
        elif tuple[0]==3:
            usage['alumni_live']=tuple[1]
            usage['alumni_usage']=tuple[2]
        elif tuple[0]==4:
            usage['student_live']=tuple[1]
            usage['student_usage']=tuple[2]
        usage['recorded_at']=tuple[3]
    print(usage)
    sql='INSERT INTO public.usage(student_live, student_usage, alumni_live, alumni_usage, staff_live, staff_usage, recorded_at) VALUES (%s, %s, %s, %s, %s, %s, %s) returning id;'
    cur.execute(sql,(usage['student_live'],usage['student_usage'], usage['alumni_live'],usage['alumni_usage'],usage['staff_live'],usage['staff_usage'],usage['recorded_at']))
    
    sql='DELETE from user_live where updated_at < (now()::timestamp - interval \'600 second\' )'
    cur.execute(sql)
    db_close(cur,con)
    return 
    
  
