import psycopg2


# def connect_db():    
#     con = psycopg2.connect(
#         dbname='fyp_db' ,
#         user='postgres' ,
#         host='localhost' ,
#         password='admin')
#     return con


def connect_db():    
    con = psycopg2.connect(
        dbname='skiller' ,
        user='codeilm' ,
        host='skiller-db-instance.cei4izxrcidm.us-east-1.rds.amazonaws.com' ,
        password='israr.codeilm')
    return con



def db_close(cur, con):
    con.commit()
    cur.close()
    con.close()


# Script to make query to db 

#     # connect the db
#     cur = con.cursor()

#     cur.execute("CREATE TABLE test(id serial PRIMARY KEY, name varchar, email varchar)")

#     con.commit()

#     # closing the db connection
#     cur.close()
#     con.close()
