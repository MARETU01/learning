Code learning repository

This repository is designed to document my code learning process and includes some related project examples.

The [Go examples](go/README.md) cover language basics, garbage collection, concurrency, benchmarks, and profiling. Start with `cd go` and run `go run ./memory/gc_basic` to see how retaining a reference affects garbage collection.

The [AI examples](ai/README.md) cover tokenization, attention, sampling, retrieval, agent workflows, and evaluation. Start offline with `python ai/llm/attention/main.py`. For live LangChain calls, copy [ai/.env.example](ai/.env.example) to `ai/.env`, fill in your provider settings, then run `python ai/langchain/chat/main.py`.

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
