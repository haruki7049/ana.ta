import gleam/erlang/process
import gleam/http/request.{type Request}
import gleam/http/response.{type Response}
import gleam/io
import gleam/option.{None}
import mist.{type Connection, type ResponseData}

pub fn main() {
  let assert Ok(_) =
    mist.new(handle_request)
    |> mist.port(8080)
    |> mist.start

  process.sleep_forever()
}

fn handle_request(req: Request(Connection)) -> Response(ResponseData) {
  mist.websocket(
    request: req,
    on_init: fn(_conn) {
      // Initialize state if needed
      #(Nil, None)
    },
    on_close: fn(_state) { io.println("Client disconnected") },
    handler: handle_message,
  )
}

fn handle_message(_state, message, _conn) {
  case message {
    mist.Text(json_str) -> {
      // Log received Nostr event string
      io.println("Received: " <> json_str)

      // In a real relay, you would:
      // 1. Parse JSON
      // 2. Validate signature
      // 3. Store in DB (e.g., SQLite/PostgreSQL)
      // 4. Broadcast to other subscribers

      mist.continue(Nil)
    }
    _ -> mist.continue(Nil)
  }
}
