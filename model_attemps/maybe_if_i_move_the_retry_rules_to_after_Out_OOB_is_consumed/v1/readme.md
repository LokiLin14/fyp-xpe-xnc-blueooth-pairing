in v1 i limited retries to at most once and added a restriction to prevent user interactions after retries

turns out the restriction wasn't strong enough and it allowed fake attacks to slip through cause the timeouts can run before a retry runs and it gets complicated TLDR; the restriction didn't prevent user interactions from restarted executions
