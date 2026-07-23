export default {
  async fetch(request: Request): Promise<Response> {
    const url = new URL(request.url);

    if (request.method === "POST" && (url.pathname === "/stt" || url.pathname === "/translate" || url.pathname === "/tts")) {
      return Response.json(
        {
          error: "Not implemented",
          route: url.pathname,
        },
        { status: 501 },
      );
    }

    return new Response("LinguaBridge Worker is running", { status: 200 });
  },
};
