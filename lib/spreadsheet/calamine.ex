defmodule Spreadsheet.Calamine do
  @moduledoc false

  config = Mix.Project.config()

  version = config[:version]

  # This fork adds Elixir code only, so it loads the precompiled NIFs published
  # by upstream. Point this at the fork if native code ever diverges.
  nif_github_url = "https://github.com/wkirschbaum/spreadsheet"

  # These targets and nif versions should correspond to the
  # .github/workflows/release.yml file.
  targets = ~w(
    aarch64-apple-darwin
    aarch64-unknown-linux-gnu
    aarch64-unknown-linux-musl
    riscv64gc-unknown-linux-gnu
    x86_64-apple-darwin
    x86_64-pc-windows-gnu
    x86_64-pc-windows-msvc
    x86_64-unknown-linux-gnu
    x86_64-unknown-linux-musl
  )

  nif_versions = ~w(
    2.16
  )

  use RustlerPrecompiled,
    otp_app: :spreadsheet,
    crate: "spreadsheet",
    base_url: "#{nif_github_url}/releases/download/v#{version}",
    version: version,
    targets: targets,
    nif_versions: nif_versions

  # `source` is `{:path, path}` or `{:binary, content}`.
  def sheet_names(_source, _include_hidden, _max_cells),
    do: :erlang.nif_error(:nif_not_loaded)

  # `sheet` is a sheet name, or `nil` to parse every sheet. `max_cells` is a
  # positive integer, or `nil` for no limit. `anchor` is `:a1` or `:data`.
  def parse(_source, _sheet, _include_hidden, _max_cells, _anchor),
    do: :erlang.nif_error(:nif_not_loaded)
end
