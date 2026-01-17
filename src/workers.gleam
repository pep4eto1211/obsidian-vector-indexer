import gleam/erlang/process.{type Subject}
import gleam/list
import gleam/option
import gleam/otp/actor

pub fn start_worker(
  initial_state: state_type,
  handle_message: fn(state_type, message_type) ->
    actor.Next(state_type, message_type),
) -> Subject(message_type) {
  let assert Ok(actor) =
    actor.new(initial_state)
    |> actor.on_message(handle_message)
    |> actor.start

  actor.data
}

pub fn run_for_each(
  items: List(item_type),
  function: fn(item_type) -> Nil,
) -> List(Subject(GenericMessage(item_type, _))) {
  use item <- list.map(items)
  let worker_subject =
    start_worker(0, fn(state: Int, message: GenericMessage(item_type, _)) {
      case message {
        Send(data) -> {
          function(data)
          actor.continue(state)
        }
        Stop -> actor.stop()
        _ -> actor.continue(state)
      }
    })

  actor.send(worker_subject, Send(item))
  worker_subject
}

pub fn map_for_each(
  items: List(item_type),
  function: fn(item_type) -> return_type,
  wait_timeout timeout: Int,
) -> List(return_type) {
  {
    use item <- list.map(items)
    {
      use state, message <- start_worker(option.None)
      case message {
        Send(data) -> actor.continue(option.Some(function(data)))
        Receive(subject) -> {
          let assert option.Some(data) = state
          actor.send(subject, data)
          actor.continue(state)
        }
        Stop -> actor.stop()
      }
    }
    |> fn(subject) {
      actor.send(subject, Send(item))
      subject
    }
  }
  |> list.map(fn(subject) { actor.call(subject, timeout, Receive) })
}

pub opaque type GenericMessage(a, b) {
  Send(data: a)
  Receive(process.Subject(b))
  Stop
}
