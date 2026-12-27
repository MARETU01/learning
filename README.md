Code learning repository

This repository is designed to document my code learning process and includes some related project examples.

The [Go examples](go/README.md) cover language basics, garbage collection, concurrency, benchmarks, and profiling. Start with `cd go` and run `go run ./memory/gc_basic` to see how retaining a reference affects garbage collection.

The [Kafka lessons](kafka/README.md) include 17 Bash exercises with Chinese notes on topics, partitions, consumer groups, replay, and transactions. Start with lesson 03 to send two messages and read them twice.

The [AI learning path](ai/README.md) includes 18 chapters on LLMs, tool calling, retrieval, agent workflows, evaluation, and deployment. Run `python ai/run.py` to list lessons or `python ai/run.py 05` for the offline agent loop. For live calls, copy [ai/.env.example](ai/.env.example) to `ai/.env`, configure your provider, and run `python ai/run.py chat --live`.

The "hotel" folder includes a website. This website project is an example website used to demonstrate how to build a simple web application. I am responsible for the back-end work.

Backend technology stack:
Backend framework: Flask, pymysql
Database: MySQL


The [web crawling examples](web_crawler_learning/) use Python and Go.

- [Python basics](web_crawler_learning/web_crawler/) cover HTTP requests and HTML parsing with Requests and Beautiful Soup.
- [Playwright](web_crawler_learning/playwright/) demonstrates browser automation.
- [League of Legends](web_crawler_learning/lol/) scripts collect champion, item, and rune data and store it in MySQL using PyMySQL.
- [Colly](web_crawler_learning/colly/) contains the Go crawlers for images and videos.


The "server" floder includes a web application done with express.js frame and bootstrap@4. At first, you should run these codes: "npm install express" and  "npm install socket.io" to install related packages. Inside the website, there are three pages, including introduction, about and quiz page.

Technology stack:
Backend: Node.js, Express, Socket,IO
Frontend: HTML, CSS, JavaScript, Bootstrap@4
