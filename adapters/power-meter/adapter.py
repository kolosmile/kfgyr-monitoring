"""Receive calibrated localhost readings and serve them to an MTConnect SHDR Agent."""
import asyncio
import json
import math
from datetime import datetime

KEYS = tuple(f"{quantity}_{phase}" for quantity in ("I", "U", "P")
             for phase in ("L1", "L2", "L3", "total"))
UNAVAILABLE = "|" + "|".join(f"{key}|UNAVAILABLE" for key in KEYS) + "\n"


class Readings(asyncio.DatagramProtocol):
    def __init__(self):
        self.clients = set()

    def datagram_received(self, data, address):
        try:
            reading = json.loads(data)
            stamp = reading["timestamp"]
            if datetime.fromisoformat(stamp).utcoffset() is None or any(c in stamp for c in "|\r\n"):
                return
            values = [reading[key] for key in KEYS]
            if not all(type(value) in (float, int) and math.isfinite(value) for value in values):
                return
        except (ValueError, KeyError, TypeError, OverflowError):
            return
        line = stamp + "|" + "|".join(f"{key}|{value}" for key, value in zip(KEYS, values)) + "\n"
        for queue in self.clients:
            if queue.full():
                queue.get_nowait()
            queue.put_nowait(line)

    async def serve(self, reader, writer):
        queue = asyncio.Queue(maxsize=32)
        self.clients.add(queue)

        async def send():
            unavailable = False
            while True:
                try:
                    line = await asyncio.wait_for(queue.get(), 1)
                    unavailable = False
                except asyncio.TimeoutError:
                    if unavailable:
                        continue
                    unavailable = True
                    line = UNAVAILABLE
                writer.write(line.encode("ascii"))
                await writer.drain()

        async def commands():
            while line := await reader.readline():
                if line.strip() == b"* PING":
                    writer.write(b"* PONG 2000\n")
                    await writer.drain()

        tasks = [asyncio.create_task(send()), asyncio.create_task(commands())]
        try:
            await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        finally:
            self.clients.remove(queue)
            for task in tasks:
                task.cancel()
            await asyncio.gather(*tasks, return_exceptions=True)
            writer.close()


async def main():
    readings = Readings()
    transport, _ = await asyncio.get_running_loop().create_datagram_endpoint(
        lambda: readings, local_addr=("127.0.0.1", 7879))
    try:
        async with await asyncio.start_server(readings.serve, "127.0.0.1", 7878) as server:
            await server.serve_forever()
    finally:
        transport.close()


if __name__ == "__main__":
    asyncio.run(main())
