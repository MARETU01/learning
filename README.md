Code learning repository

This repository is designed to document my code learning process and includes some related project examples.

The [Go examples](go/README.md) cover language basics, garbage collection, concurrency, benchmarks, and profiling. Start with `cd go` and run `go run ./memory/gc_basic` to see how retaining a reference affects garbage collection.

The [Kafka lessons](kafka/README.md) include 17 Markdown guides with copyable Bash commands and Chinese notes on topics, partitions, consumer groups, replay, and transactions. Check the three-node cluster in lesson 01, then send two messages and read them twice in [lesson 03](kafka/03_生产者Producer与消费者Consumer.md).

The [MySQL 8.4](mysql/README.md) and [PostgreSQL 17](postgresql/README.md) lessons use the same shop data and matching chapter numbers. Compare joins, execution plans, concurrent transactions, JSON queries, and backup recovery across both databases.

The [AI learning path](ai/README.md) includes 18 chapters on LLMs, tool calling, retrieval, agent workflows, evaluation, and deployment. Run `python ai/run.py` to list lessons or `python ai/run.py 05` for the offline agent loop. For live calls, copy [ai/.env.example](ai/.env.example) to `ai/.env`, configure your provider, and run `python ai/run.py chat --live`.

The [web crawling examples](web_crawler_learning/) use Python and Go.

- [Python basics](web_crawler_learning/web_crawler/) cover HTTP requests and HTML parsing with Requests and Beautiful Soup.
- [Playwright](web_crawler_learning/playwright/) demonstrates browser automation.
- [League of Legends](web_crawler_learning/lol/) scripts collect champion, item, and rune data and store it in MySQL using PyMySQL.
- [Colly](web_crawler_learning/colly/) contains the Go crawlers for images and videos.
