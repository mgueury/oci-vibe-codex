
import os
import traceback

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import PlainTextResponse
from openapi_yaml import register_openapi_yaml


import oracledb

app = FastAPI()
register_openapi_yaml(app)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/dept")
def dept():
    
    a = []
    try:
        conn = oracledb.connect(
          user=os.getenv('DB_USER'),
          password=os.getenv('DB_PASSWORD'),
          dsn=os.getenv('DB_URL'))
        print("Successfully connected to database", flush=True)
        cursor = conn.cursor()
        cursor.execute("SELECT deptno, dname, loc FROM dept")
        deptRows = cursor.fetchall()
        for row in deptRows:
            a.append( {"deptno": row[0], "dname": row[1], "loc": row[2]} )
    except Exception as e:
        print(traceback.format_exc(), flush=True)
        print(e, flush=True)
    finally:
        cursor.close() 
        conn.close()  
    print(a, flush=True)
    return a


@app.get("/info", response_class=PlainTextResponse)
def info():
    return "Public Compute - Oracle Autonomous Database - Python - HTML - FastAPI"


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8080
    )