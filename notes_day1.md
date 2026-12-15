## Milestone 1: Application investigation
Goal: Understand how the three applications communicate with Redis and PostgreSQL before building the AWS infrastructure.

The applications need to know two things:
- Where the databases are located (hostname and port). (Answer: They use environment variables containing hostnames. If those variables aren't there, they use default names.)
- How to connect to them (username, password and database name, where applicable). (Everything uses postgres as the value)

They get this information from environment variables. So we can run this command
`grep -RniE 'REDIS|POSTGRES|DATABASE|DB_HOST' vote worker result`


1. Vote - Python
- `redis_host = os.getenv('REDIS_HOST', 'redis’)` 
# Look for an environment variable called REDIS_HOST. If there isn’t one, use redis as the hostname.

- `redis_port = int(os.getenv('REDIS_PORT', 6379))` 
# Look for REDIS_PORT. If one isn't supplied, use port 6379.

- `g.redis = Redis(host=redis_host, port=redis_port, db=0, socket_timeout=5)` 
# Create a Redis connection using that hostname and port. db=0 selects Redis's logical database number 0.

## What this proves: 
- Vote is configured to send its data to Redis, using the hostname redis and port 6379 by default.

### Infrastructure-wise: The machine running Vote needs network access to the machine running Redis on TCP port 6379.

## 2. Worker - .NET

- `var dbHost = Environment.GetEnvironmentVariable("DB_HOST") ?? "db";`
  # Look for an environment variable called DB_HOST. If there isn't one, use db as the PostgreSQL hostname.

- `var dbUsername = Environment.GetEnvironmentVariable("DB_USERNAME") ?? "postgres";`
  # Look for DB_USERNAME. If it isn't supplied, use postgres as the username.

- `var dbPassword = Environment.GetEnvironmentVariable("DB_PASSWORD") ?? "postgres";`
  # Look for DB_PASSWORD. If it isn't supplied, use postgres as the password.

- `var dbName = Environment.GetEnvironmentVariable("DB_NAME") ?? "postgres";`
  # Look for DB_NAME. If it isn't supplied, use postgres as the database name.

- `var redisHost = Environment.GetEnvironmentVariable("REDIS_HOST") ?? "redis";`
  # Look for REDIS_HOST. If it isn't supplied, use redis as the Redis hostname.

- `var pgConnectionString = $"Server={dbHost};Username={dbUsername};Password={dbPassword};Database={dbName}";`
  # Combine the PostgreSQL hostname, username, password and database name into one connection string. This gives the Worker the information it needs to connect to PostgreSQL.

- `var redisConnectionString = redisHost;`
  # Store the Redis hostname so the Worker can use it when connecting to Redis.

### What this proves:
- The Worker is wired communicate with both Redis and PostgreSQL.
- By default, it looks for Redis at redis and PostgreSQL at db.
- By deffault PostgreSQL username, password and database name are all postgres. Yikes!

### Infrastructure-wise: The machine running Worker needs network access to Redis on TCP port 6379 and PostgreSQL on TCP port 5432.

## 3. Result - Node.js

- `var pgUser = process.env.PG_USER || 'postgres';`
  # Look for an environment variable called PG_USER. If there isn't one, use postgres as the PostgreSQL username.

- `var pgPassword = process.env.PG_PASSWORD || 'postgres';`
  # Look for PG_PASSWORD. If it isn't supplied, use postgres as the PostgreSQL password.

- `var pgDatabase = process.env.PG_DATABASE || 'postgres';`
  # Look for PG_DATABASE. If it isn't supplied, use postgres as the database name.

- `var connectionString = \`postgresql://${pgUser}:${pgPassword}@${pgHost}:${pgPort}/${pgDatabase}\`;`
  # Combine the username, password, hostname, port and database name into one PostgreSQL connection address.

### What this proves:
- Result is configured to connect to PostgreSQL.
- By default, it uses postgres for the username, password and database name.
- We still need to confirm where pgHost and pgPort get their values in the code.

### Infrastructure-wise: The machine running Result needs network access to PostgreSQL on TCP port 5432.



Ami Update 1: I forgot that local referneces for terraform will give us a syntax error if we use -. So I changed my igw-main name to igw_main

Ami Update 2: Why dont we make 2 private subnets for different responsibilities? Does it cost more? It it more work? Whats up?
- Asked Miguel. He said it's cool! It's actually the norm!

Pros:
1. Separation: Worker and Data have different subnet boundaries and can have different routing policies in future.
2. Availability Zone: The two private subnets occupy different Availability Zones.
3. Scalability: We can later expand either tier independently.
4. Security: We retain separate security groups for each server.

