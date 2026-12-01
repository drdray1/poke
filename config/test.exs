import Config

# Per-worktree isolation. Inside a git worktree (`.git` is a file, as in the
# OpenCode server's /workspace/worktrees/*), the test database partition and the
# test HTTP port default to values derived from the worktree name, so two suites
# can run at once without sharing the test DB or port 4002. An explicit
# MIX_TEST_PARTITION / TEST_HTTP_PORT always wins; a normal checkout and CI keep
# the original database name and 4002 unchanged.
worktree =
  1..4
  |> Enum.map(&Path.expand(String.duplicate("../", &1) <> ".git", __DIR__))
  |> Enum.find(&File.regular?/1)
  |> case do
    nil ->
      nil

    git_file ->
      git_file
      |> Path.dirname()
      |> Path.basename()
      |> String.downcase()
      |> String.replace(~r/[^a-z0-9_]/, "_")
  end

test_partition =
  System.get_env("MIX_TEST_PARTITION") || if(worktree, do: "_" <> worktree, else: "")

test_http_port =
  System.get_env("TEST_HTTP_PORT") ||
    if(worktree, do: Integer.to_string(4100 + :erlang.phash2(worktree, 800)), else: "4002")

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :poke, Poke.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "poke_test#{test_partition}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :poke, PokeWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: String.to_integer(test_http_port)],
  secret_key_base: "mkYXmoT9MkYv7tubRNDfG5R6b1Wu1FvQuQC72zk4kc2c8Mp35Ozpe50j9rYMozUT",
  server: false

# In test we don't send emails
config :poke, Poke.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
