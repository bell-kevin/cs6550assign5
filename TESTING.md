# Testing Notes

Commands run in order:

1. `apt-get update`
2. `apt-get install -y postgresql`
3. `pg_ctlcluster 16 main start`
4. `sudo -u postgres createdb cs6550assign5`
5. `sudo -u postgres psql -d cs6550assign5 -f /workspace/cs6550assign5/DDL.sql`
6. `sudo -u postgres psql -d cs6550assign5 -f /workspace/cs6550assign5/assignment2_q1.sql`
7. `sudo -u postgres psql -d cs6550assign5 -f /workspace/cs6550assign5/smallRelationsInsertFile.sql`
8. `sudo -u postgres psql -d cs6550assign5 -f /workspace/cs6550assign5/assignment5.sql`
9. `sudo -u postgres psql -d cs6550assign5 -f /workspace/cs6550assign5/test_queries.sql`
