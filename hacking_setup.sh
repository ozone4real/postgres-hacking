# cd into the code directory

./configure --prefix=/usr/local/pgsql --enable-debug --without-icu --with-readline  --with-zlib CFLAGS="-O0 -g3"
make install DESTDIR=$(pwd)/install -C . -j$(sysctl -n hw.ncpu)

install/usr/local/pgsql/bin/initdb -D ~/postgres_hacking_dbs/testdb-18
# start as daemon
install/usr/local/pgsql/bin/pg_ctl -D ~/postgres_hacking_dbs/testdb-18 -o "--port=5439" start

# create a db for testing
install/usr/local/pgsql/bin/createdb testdb -p 5439

# Start LLDB with the postgres binary
lldb install/usr/local/pgsql/bin/postgres

# In LLDB, set breakpoints first
(lldb) breakpoint set --file pathkeys.c --line 517
(lldb) breakpoint set --file indxpath.c --line 984

# Run in single-user mode
(lldb) run --single -D ~/postgres_hacking_dbs/testdb-18 testdb