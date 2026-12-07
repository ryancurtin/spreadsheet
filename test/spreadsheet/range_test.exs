defmodule Spreadsheet.RangeTest do
  use ExUnit.Case, async: true

  @fixtures Path.expand("../fixtures", __DIR__)

  # The offset fixtures hold data from C3 to E6.
  @rows_from_data [
    ["name", "value", nil],
    ["a", 1.0, nil],
    [nil, nil, nil],
    [nil, nil, true]
  ]

  for file <- ~w(offset.xlsx offset.xls offset.ods) do
    test "#{file}: returns the data's start position and rows" do
      path = Path.join(@fixtures, unquote(file))

      assert Spreadsheet.parse_with_range(path, sheet: "Offset") ==
               {:ok, {2, 2, @rows_from_data}}

      content = File.read!(path)

      assert Spreadsheet.parse_with_range(content,
               sheet: "Offset",
               format: :binary
             ) ==
               {:ok, {2, 2, @rows_from_data}}
    end
  end

  test "returns the start position for .xlsb" do
    path = Path.join(@fixtures, "types.xlsb")

    assert Spreadsheet.parse_with_range(path, sheet: "Offset") ==
             {:ok, {2, 2, [["C3"]]}}
  end

  test "a sheet starting at A1 has a zero offset" do
    path = Path.join(@fixtures, "test_file_1.xlsx")

    assert {:ok, rows} = Spreadsheet.parse(path, sheet: "Sheet1")

    assert Spreadsheet.parse_with_range(path, sheet: "Sheet1") ==
             {:ok, {0, 0, rows}}
  end

  test "requires a sheet name" do
    path = Path.join(@fixtures, "offset.xlsx")

    assert_raise ArgumentError,
                 "expected :sheet to be a sheet name, got: nil",
                 fn ->
                   Spreadsheet.parse_with_range(path)
                 end
  end

  test "rejects options that do not apply" do
    path = Path.join(@fixtures, "offset.xlsx")

    assert_raise ArgumentError, ~r/unknown keys \[:anchor\]/, fn ->
      Spreadsheet.parse_with_range(path, sheet: "Offset", anchor: :data)
    end
  end

  test "returns errors for invalid formats" do
    path = Path.join(@fixtures, "offset.xlsx")

    assert Spreadsheet.parse_with_range(path, sheet: "Offset", format: :invalid) ==
             {:error,
              "Invalid format option: :invalid. Expected :filename or :binary"}
  end

  test "respects the max_cells budget" do
    path = Path.join(@fixtures, "offset.xlsx")

    assert Spreadsheet.parse_with_range(path, sheet: "Offset", max_cells: 30) ==
             {:ok, {2, 2, @rows_from_data}}

    assert Spreadsheet.parse_with_range(path, sheet: "Offset", max_cells: 29) ==
             {:error,
              ~s|sheet "Offset" has 6 rows × 5 columns (30 cells), | <>
                "above the :max_cells limit of 29"}
  end
end
