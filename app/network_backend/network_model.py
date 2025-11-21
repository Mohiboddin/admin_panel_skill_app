from app.db import connect_db, db_close


def connection_date_wise_model():
    print('in modal connection_date_wise_model')
    con=connect_db()
    cur = con.cursor()
    sql='(Select count(*), date(response_at) as date, 1 as type from connection_message where allow=True and (response_at > current_date - interval \'10\' day) group by date(response_at)  limit 10) UNION (Select count(*), date(in_history) as date, 2 as type from connection_history where (in_history > current_date - interval \'10\' day) group by date(in_history) limit 10)'
    cur.execute(sql)
    data=cur.fetchall()
    payload=[]
    for tuple in data:
        payload.append({ "count":tuple[0],"date":tuple[1],"type":tuple[2]})
    if len(payload)!=0:
        return payload
    else: return None
