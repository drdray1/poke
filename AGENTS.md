# Poke

Phoenix LiveView app (`:poke`) with Ecto/Postgres, LiveView, Tailwind and
esbuild. Follow the README for what the product does.

## Running it

```bash
mix setup
mix phx.server     # http://localhost:4000
mix test           # creates + migrates the test DB itself
```

Test database is `poke_test` plus `MIX_TEST_PARTITION` when set; the test
endpoint listens on port 4002.


## Phoenix conventions

- LiveView templates start with `<Layouts.app flash={{@flash}} ...>` and pass
  `current_scope` when the app uses auth. Use `<.input>` and `<.icon>` from
  core components.
- Forms: `to_form/2` in the LiveView, `<.form for={{@form}}>` with a unique id;
  never touch a changeset in a template. Use streams for collections.
- External HTTP uses `Req`. Tests must not call live broker, CMS, or AI APIs.

