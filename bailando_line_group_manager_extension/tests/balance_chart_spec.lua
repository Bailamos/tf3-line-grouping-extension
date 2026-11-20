local util = require("bailando_line_group_manager_extension.content.gui.utils.balance_chart_util")

local assertions = require("luassert")
describe("chart tests", function()
  describe("combineBalanceChartResultsForLines", function()
    it("should preserve a single chart series and recalculate its axis", function()
      local testChart = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {3000, 3000}},
          {{0, 1}, {1000, 1500}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1500, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineBalanceChartResultsForLines({testChart})

      assertions.same(testChart.series, result.series)
      assertions.same({0, 4000}, result.yRange)
      assertions.same({0, 1000, 2000, 3000, 4000}, result.yMarkers)
    end)

    it("should combine series data for 2 charts", function()
      local testChart1 = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {3000, 3000}},
          {{0, 1}, {1000, 1500}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1500, 3000},
        numPotentialGroups = 2,
      }
      local testChart2 = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {2000, 3000}},
          {{0, 1}, {1500, 1500}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1500, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineBalanceChartResultsForLines({testChart1, testChart2})

      assertions.same({0, 8000}, result.yRange)
      assertions.same({0, 2000, 4000, 6000, 8000}, result.yMarkers)
      assertions.same(result.series, {
        {{0, 1}, {5000, 6000}},
        {{0, 1}, {2500, 3000}},
      })
    end)

    it("should match buckets and leave inputs unchanged", function()
      local first = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {100, 200}},
          {{0, 1}, {40, 50}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local second = {
        xRange = {1, 2},
        yRange = {0, 3000},
        series = {
          {{1, 2}, {300, 400}},
          {{1, 2}, {60, 70}},
        },
        xMarkers = {1, 2},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineBalanceChartResultsForLines({first, second})
      assertions.same({
        {{0, 1, 2}, {100, 500, 400}},
        {{0, 1, 2}, {40, 110, 70}},
      }, result.series)
      assertions.same({100, 200}, first.series[1][2])
      assertions.same({300, 400}, second.series[1][2])
    end)

    local function chartWithValues(income, costs)
      return {
        xRange = {0, 1},
        yRange = {0, 1},
        series = {
          {{0, 1}, income},
          {{0, 1}, costs},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1},
        numPotentialGroups = 2,
      }
    end

    it("should use the largest value across income and costs for the axis", function()
      local result = util.combineBalanceChartResultsForLines({
        chartWithValues({100, 200}, {8000, 9000}),
        chartWithValues({100, 200}, {9000, 8430}),
      })
      assertions.same({0, 20000}, result.yRange)
      assertions.same({0, 5000, 10000, 15000, 20000}, result.yMarkers)
    end)

    it("should give zero values a nonzero axis range", function()
      local result = util.combineBalanceChartResultsForLines({chartWithValues({0, 0}, {0, 0})})
      assertions.same({0, 1}, result.yRange)
      assertions.same({0, 0.5, 1}, result.yMarkers)
    end)

    it("should include negative values in the axis range", function()
      local result = util.combineBalanceChartResultsForLines({chartWithValues({-100, 200}, {0, 0})})
      assertions.same({-200, 300}, result.yRange)
      assertions.same({-200, -100, 0, 100, 200, 300}, result.yMarkers)
    end)

    it("should handle no charts", function()
      local result = util.combineBalanceChartResultsForLines({})
      assertions.same({}, result.series)
      assertions.equals(0, result.numPotentialGroups)
    end)

    it("should match charts with different number of buckets", function()
      local first = {
        xRange = {1, 1},
        yRange = {0, 3000},
        series = {
          {{1}, {200}},
          {{1}, {50}},
        },
        xMarkers = {1},
        yMarkers = {3000},
        numPotentialGroups = 1,
      }
      local second = {
        xRange = {1, 2},
        yRange = {0, 3000},
        series = {
          {{1, 2}, {300, 400}},
          {{1, 2}, {60, 70}},
        },
        xMarkers = {1, 2},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineBalanceChartResultsForLines({first, second})

      assertions.same({
        {{1, 2}, {500, 400}},
        {{1, 2}, {110, 70}},
      }, result.series)
    end)

    it("should match charts with no interlaping buckets", function()
      local first = {
        xRange = {1, 1},
        yRange = {0, 3000},
        series = {
          {{1}, {200}},
          {{1}, {50}},
        },
        xMarkers = {1},
        yMarkers = {3000},
        numPotentialGroups = 1,
      }
      local second = {
        xRange = {2, 3},
        yRange = {0, 3000},
        series = {
          {{2, 3}, {300, 400}},
          {{2, 3}, {60, 70}},
        },
        xMarkers = {2, 3},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineBalanceChartResultsForLines({first, second})

      assertions.same({
        {{1, 2, 3}, {200, 300, 400}},
        {{1, 2, 3}, {50, 60, 70}},
      }, result.series)
    end)

    it("should combine x markers from non-overlapping buckets", function()
      local first = {
        xRange = {1, 1},
        yRange = {0, 3000},
        series = {
          {{1}, {200}},
          {{1}, {50}},
        },
        xMarkers = {1},
        yMarkers = {3000},
        numPotentialGroups = 1,
      }
      local second = {
        xRange = {2, 3},
        yRange = {0, 3000},
        series = {
          {{2, 3}, {300, 400}},
          {{2, 3}, {60, 70}},
        },
        xMarkers = {2, 3},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineBalanceChartResultsForLines({first, second})

      assertions.same({1, 2, 3}, result.xMarkers)
    end)

    
    it("should combine x markers from non-overlapping buckets when they are not in order", function()
      local first = {
        xRange = {2, 3},
        yRange = {0, 3000},
        series = {
          {{2, 3}, {300, 400}},
          {{2, 3}, {60, 70}},
        },
        xMarkers = {2, 3},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local second = {
        xRange = {1, 1},
        yRange = {0, 3000},
        series = {
          {{1}, {200}},
          {{1}, {50}},
        },
        xMarkers = {1},
        yMarkers = {3000},
        numPotentialGroups = 1,
      }
      local result = util.combineBalanceChartResultsForLines({first, second})

      assertions.same({1, 2, 3}, result.xMarkers)
    end)
  end)

  describe("combineStackedBalanceChartResultsForLines", function()
    it("should handle no charts", function()
      local result = util.combineStackedBalanceChartResultsForLines({})
      assertions.same({}, result.series)
      assertions.equals(0, result.numPotentialGroups)
    end)
    
    it("should preserve a single chart income series and recalculate its axis", function()
      local testChart = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {3000, 3000}},
          {{0, 1}, {1000, 1500}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1500, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineStackedBalanceChartResultsForLines({testChart})

      assertions.same(result.series,  {{{0, 1}, {3000, 3000}}})
    end)

    it("should combine income series data for 2 charts", function()
      local testChart1 = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {3000, 3000}},
          {{0, 1}, {1000, 1500}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1500, 3000},
        numPotentialGroups = 2,
      }
      local testChart2 = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {2000, 3000}},
          {{0, 1}, {1500, 1500}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 1500, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineStackedBalanceChartResultsForLines({testChart1, testChart2})

      assertions.same(result.series, {
        {{0, 1}, {3000, 3000}},
        {{0, 1}, {2000, 3000}},
      })
    end)

    it("should combine x markers", function()
      local first = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {100, 200}},
          {{0, 1}, {40, 50}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local second = {
        xRange = {1, 2},
        yRange = {0, 3000},
        series = {
          {{1, 2}, {300, 400}},
          {{1, 2}, {60, 70}},
        },
        xMarkers = {1, 2},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineStackedBalanceChartResultsForLines({first, second})

      assertions.same(result.xMarkers, {0, 1, 2})
    end)

    it("should make x values equal for bars", function()
      local first = {
        xRange = {0, 1},
        yRange = {0, 3000},
        series = {
          {{0, 1}, {100, 200}},
          {{0, 1}, {40, 50}},
        },
        xMarkers = {0, 1},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local second = {
        xRange = {1, 2},
        yRange = {0, 3000},
        series = {
          {{1, 2}, {300, 400}},
          {{1, 2}, {60, 70}},
        },
        xMarkers = {1, 2},
        yMarkers = {0, 3000},
        numPotentialGroups = 2,
      }
      local result = util.combineStackedBalanceChartResultsForLines({first, second})

      assertions.same(result.series, {
        {{0, 1, 2}, {100, 200, 0}},
        {{0, 1, 2}, {0, 300, 400}}
      })

      local withCosts = util.combineStackedBalanceChartResultsForLines({first, second}, true)
      local positions = {-0.2, 0.2, 0.8, 1.2, 1.8, 2.2}
      assertions.same({
        {positions, {100, 0, 200, 0, 0, 0}},
        {positions, {0, 0, 300, 0, 400, 0}},
        {positions, {0, 40, 0, 50, 0, 0}},
        {positions, {0, 0, 0, 60, 0, 70}},
      }, withCosts.series)
      assertions.same({0, 200, 400, 600}, withCosts.yMarkers)
    end)
  end)
end)
