export default {
  async fetch(request, env) {
    return env.MONITOR_WORKER.fetch(request);
  },
};
