import asyncio


async def retry(read, attempts, seconds):
    # 单个总超时覆盖所有尝试，外层取消不会被捕获为普通异常。
    async with asyncio.timeout(seconds):
        for n in range(attempts):
            try:
                return await read()
            except ConnectionError:
                if n == attempts - 1:
                    raise
                await asyncio.sleep(0.01 * 2**n)
    raise ValueError("至少尝试一次")


async def demo():
    count = 0

    async def flaky():
        nonlocal count
        count += 1
        if count == 1:
            raise ConnectionError("暂时不可用")
        return "读取成功"

    print(await retry(flaky, 3, 1), "尝试次数", count)
    try:
        await retry(lambda: asyncio.sleep(1), 3, 0.01)
    except TimeoutError:
        print("超过总时限，取消挂起任务")


if __name__ == "__main__":
    asyncio.run(demo())
