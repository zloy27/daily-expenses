"""Запуск только на отдельной учебной базе после seed.py."""
from fastapi.testclient import TestClient
from main import app
from database import get_connection
import secrets

c=TestClient(app)
login=secrets.token_hex(8)
auth=dict(login=login,password=secrets.token_urlsafe(16))
assert c.get('/receipts').status_code==401
assert c.post('/register',json=dict(**auth,user_name='Тест',user_surname='Тест',birth='2000-01-10')).is_success
assert c.post('/login',json=auth).is_success
assert c.get('/').is_success
assert c.post('/categories',json={'product_category_name':'X'}).status_code==403
item=dict(product_name='Тест',product_count=2,product_price='80.50',product_category_id=1)
data=dict(date='2026-01-01',items=[item])
r=c.post('/receipts',json=data)
assert r.is_success,r.text
rid=r.json()
url=f'/receipts/{rid}'
assert c.get(url).json()['total_price']==161
data['items'].append(dict(item,product_category_id=999999))
assert c.put(url,json=data).status_code==422
assert c.get(url).json()['total_price']==161
data['items'][1]['product_category_id']=2
assert c.put(url,json=data).json()==rid
assert c.get(url).json()['total_price']==322
assert len(c.get('/summary?month=2026-01-01').json())==2
assert c.delete(url).is_success
assert c.get(url).status_code==404
assert c.get('/receipts').json()==[]
with get_connection() as db:
 assert db.execute('select count(*) from receipt_story where id_old_receipt=%s',(rid,)).fetchone()[0]==2
with open('static/example.csv','rb') as f:
 assert c.post('/receipts/upload',files={'file':('test.csv',f)}).is_success
assert c.post('/logout').is_success
assert c.get('/receipts').status_code==401
print('OK')

