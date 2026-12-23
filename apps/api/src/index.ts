export interface Env {
  DB: D1Database;
  APP_ENV?: string;
  APP_ORIGIN?: string;
}

type ApiError = {
  error: {
    code: string;
    message: string;
    request_id: string;
  };
};

function jsonResponse(
  data: unknown,
  status = 200,
  requestId = crypto.randomUUID(),
  origin: string | null = null,
  allowedOrigin?: string
): Response {
  const headers = new Headers({
    "content-type": "application/json; charset=utf-8",
    "cache-control": "no-store",
    "x-request-id": requestId
  });

  if (origin && allowedOrigin && origin === allowedOrigin) {
    headers.set("access-control-allow-origin", allowedOrigin);
    headers.set("vary", "Origin");
  }

  return new Response(JSON.stringify(data), { status, headers });
}

function errorResponse(
  code: string,
  message: string,
  status: number,
  requestId: string,
  origin: string | null,
  allowedOrigin?: string
): Response {
  const body: ApiError = {
    error: { code, message, request_id: requestId }
  };
  return jsonResponse(body, status, requestId, origin, allowedOrigin);
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const requestId = request.headers.get("cf-ray") ?? crypto.randomUUID();
    const origin = request.headers.get("origin");

    if (request.method === "OPTIONS") {
      const headers = new Headers({
        "access-control-allow-methods": "GET, POST, DELETE, OPTIONS",
        "access-control-allow-headers": "content-type, authorization, idempotency-key",
        "access-control-max-age": "86400",
        "vary": "Origin"
      });

      if (origin && env.APP_ORIGIN && origin === env.APP_ORIGIN) {
        headers.set("access-control-allow-origin", env.APP_ORIGIN);
      }

      return new Response(null, { status: 204, headers });
    }

    if (url.pathname === "/api/v1/health" && request.method === "GET") {
      try {
        const result = await env.DB.prepare("SELECT 1 AS ok").first<{ ok: number }>();
        if (!result || result.ok !== 1) {
          throw new Error("D1 health query returned an unexpected result");
        }

        return jsonResponse(
          {
            success: true,
            service: "cartoon-seller-ai-api",
            environment: env.APP_ENV ?? "unknown",
            database: "connected",
            version: "0.1.0"
          },
          200,
          requestId,
          origin,
          env.APP_ORIGIN
        );
      } catch {
        return errorResponse(
          "database_unavailable",
          "The API is running, but its database is not available.",
          503,
          requestId,
          origin,
          env.APP_ORIGIN
        );
      }
    }

    if (url.pathname === "/api/v1/workflows" && request.method === "GET") {
      try {
        const result = await env.DB.prepare(
          `SELECT workflow_key, version, display_name, description,
                  input_schema_json, options_schema_json
           FROM workflow_configs
           WHERE is_enabled = 1
           ORDER BY workflow_key, version DESC`
        ).all<{
          workflow_key: string;
          version: number;
          display_name: string;
          description: string | null;
          input_schema_json: string;
          options_schema_json: string;
        }>();

        const workflows = (result.results ?? []).map((row) => ({
          key: row.workflow_key,
          version: row.version,
          name: row.display_name,
          description: row.description,
          input_schema: JSON.parse(row.input_schema_json),
          options_schema: JSON.parse(row.options_schema_json)
        }));

        return jsonResponse(
          { success: true, workflows },
          200,
          requestId,
          origin,
          env.APP_ORIGIN
        );
      } catch {
        return errorResponse(
          "workflow_catalog_unavailable",
          "The workflow catalog is not available. Check that the database migration has been applied.",
          503,
          requestId,
          origin,
          env.APP_ORIGIN
        );
      }
    }

    if (
      url.pathname === "/api/v1/jobs" &&
      request.method === "POST"
    ) {
      return errorResponse(
        "authentication_not_configured",
        "Job creation is disabled until an authentication provider and ownership checks are configured.",
        501,
        requestId,
        origin,
        env.APP_ORIGIN
      );
    }

    return errorResponse(
      "not_found",
      "The requested API route was not found.",
      404,
      requestId,
      origin,
      env.APP_ORIGIN
    );
  }
};
