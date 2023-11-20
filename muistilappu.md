```
python -m venv .venv
which python
where python
mkdir -p data/datalake
mkdir -p data/warehouse
mkdir -p src/playground
pip install -r requirements.txt

dbt build --> TÄHÄN SELITYS
 
```
#KOMENTOJA

#python -m venv .venv           - TÄHÄN SELITYS
#source .venv/Scripts/activate  - tällä saa käynnistettyä virtuaaliympäristön (projektin juurikansiossa)
#deactivate                     - deactivoi virtuaaliympäristö

´´´
dbt build 
dbt docs generate
dbt docs serve

´´´
siivoustyökalu:
dbt run-operation drop_old_relations