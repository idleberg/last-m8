# 0005: Queue

**What to build:** Scrobbles made offline, during a Last.fm outage or while not connected are kept and sent later, so none get lost ([ADR 0003](../adr/0003-scrobble-queue.md)).

**Blocked by:** 0004 Scrobble

**Status:** done

- [x] The queue is flushed on connect, at launch and every five minutes while scrobbles wait
- [x] Scrobbles are sent in batches of up to 50, and a batch is removed only after Last.fm accepts it
- [x] Scrobbles older than 14 days are dropped
- [x] While scrobbles wait, the status line says so, such as "3 scrobbles queued, offline"; it clears once they're sent
- [x] Quitting mid-send loses nothing
- [x] A unit test covers the queue surviving a reload and dropping old scrobbles
