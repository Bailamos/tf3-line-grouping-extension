local util = require("bailando_line_overview_extension.content.gui.utils.balance_chart_util")

local assertions = require("luassert")

describe("combineBalanceChartResultsForLines", function()
  it("returns the placeholder chart", function()
    local actual = util.combineBalanceChartResultsForLines({})
    local expected = {
      xRange = {0, 1},
      yRange = {0, 3000},
      series = {
        {{0, 1}, {2000, 3000}},
        {{0, 1}, {1000, 1500}},
      },
      xMarkers = {0, 1},
      yMarkers = {0, 1500, 3000},
      numPotentialGroups = 2,
    }
    assertions.same(expected, actual)
  end)
end)
