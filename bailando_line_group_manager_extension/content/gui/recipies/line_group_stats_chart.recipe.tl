local react = ug_require("::/gui/main/react.lua") as React
local builtin = ug_require("::/gui/main/builtin.lua") as Builtin
local color_util = ug_require("::/gui/main/color_util.tl") as ColorUtil
local styleutil = ug_require("::/gui/main/styleutil.tl") as StyleUtil
local lineGroupsUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/line_groups.util.tl")
  as LineGroupsUtil
local entity_util = ug_require("::/scripts/entity_util.tl") as EntityUtil
local defaultColors = api.gui.genericRep.findAndGet("::/gui/main/default_colors.gres").data as DefaultColors
local engine_react_util = ug_require("::/gui/main/engine_react_util.tl") as EngineReactUtil
local balanceChartUtil = ug_require("bailando_line_group_manager_extension::/gui/utils/balance_chart_util.tl")
  as BalanceChartUtil

local LineGroupBalanceChart = react.RegisterRecipe(
  "LineGroupBalanceChart",
  function(groupId: integer): TreeNodeId
    local config: ChartConfig = api.type.ChartConfig.new()
    config.count = 5
    config.yStepScale = 1.5
    config.minCount = 1

    local lineGroupAccountChartState: ReactStateT<BalanceChartData> = engine_react_util.useStepState(
      function(): BalanceChartData
        local groupLines = lineGroupsUtil.getLineIdsForGroup(groupId)
        local lineCharts: {ChartResult} = {}
        for _, lineId in ipairs(groupLines) do
          local line = entity_util.makeEntityAndRevision(lineId).entity
          local lineAccountChart = api.engine.util.finance.getAccountChart(line, config)

          lineCharts[#lineCharts + 1] = lineAccountChart
        end

        local lineGroupAccountChart = balanceChartUtil.combineBalanceChartResultsForLines(lineCharts)

        return lineGroupAccountChart
      end
    )

    local lineGroupAccountChart = lineGroupAccountChartState:old()
    local isLineGroupChartEmpty = lineGroupAccountChart.numPotentialGroups == 0
    local chart = builtin.Chart(
      {
        meta = {
          class = "font-scale-body",
          styleSheet = styleutil.makeStyle(
            {
              size = {400, 360},
            }
          ),
        },
        xAxisLabelFormatter = function(value: number): string
          return api.engine.util.chart.getChartLabel(config, math.floor(value), false)
        end,
        yAxisLabelFormatter = function(value: number): string return api.util.formatMoney(math.floor(value)) end,
        xAxisMarkers = lineGroupAccountChart.xMarkers,
        yAxisMarkers = lineGroupAccountChart.yMarkers,
        xAxisMin = 0,
        xAxisMax = 6,
        yAxisMin = 0,
        yAxisMax = math.max(table.unpack(lineGroupAccountChart.yMarkers)),
        series = isLineGroupChartEmpty and {}
          or {
            builtin.Series(
              {
                label = "Income",
                type = "BAR",
                color = color_util.toVec4(defaultColors.Positive),
                lineWidth = 10.0,
                xValues = lineGroupAccountChart.series[1][1],
                yValues = lineGroupAccountChart.series[1][2],
              }
            ),
            builtin.Series(
              {
                label = "Running Costs",
                type = "BAR",
                color = color_util.toVec4(defaultColors.Negative),
                lineWidth = 10.0,
                xValues = lineGroupAccountChart.series[2][1],
                yValues = lineGroupAccountChart.series[2][2],
              }
            ),
          },
      }
    )
    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {chart},
      }
    )
  end
)

local record StackedBalanceChartState
  chart: BalanceChartData
  lineColors: {Vec4f}
  lineNames: {string}
end

local StackedBalanceChart = react.RegisterRecipe(
  "StackedBalanceChart",
  function(groupId: integer): TreeNodeId
    local config: ChartConfig = api.type.ChartConfig.new()
    config.count = 5
    config.yStepScale = 1.5
    config.minCount = 1

    local lineGroupAccountChartState: ReactStateT<StackedBalanceChartState> = engine_react_util.useStepState(
      function(): StackedBalanceChartState
        local groupLines = lineGroupsUtil.getLineIdsForGroup(groupId)
        local lineCharts: {ChartResult} = {}
        local lineColors: {Vec4f} = {}
        local lineNames: {string} = {}
        for i, lineId in ipairs(groupLines) do
          local line = entity_util.makeEntityAndRevision(lineId).entity
          lineCharts[i] = api.engine.util.finance.getAccountChart(line, config)
          lineNames[i] = api.engine.util.getEntityName(line) or ("Income " .. tostring(i))

          local colorComponent = api.engine.getComponent(line, api.type.ComponentType.COLOR) as Engine.Component.Color
          lineColors[i] = api.type.Vec4f.new(colorComponent.color, 1.0)
        end

        return {
          chart = balanceChartUtil.combineStackedBalanceChartResultsForLines(lineCharts, true),
          lineColors = lineColors,
          lineNames = lineNames,
        }
      end
    )

    local state = lineGroupAccountChartState:old()
    local lineGroupAccountChart = state.chart
    local chartSeries: {TreeNodeId} = {}
    for i, series in ipairs(lineGroupAccountChart.series) do
      local isCost = i > #state.lineNames
      local lineIndex = isCost and i - #state.lineNames or i
      chartSeries[i] = builtin.Series(
        {
          label = (isCost and "Running Costs" or "Income"),
          type = "STACKED_BAR",
          color = state.lineColors[lineIndex],
          xValues = series[1],
          yValues = series[2],
          lineWidth = 50.0,
        }
      )
    end

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {
          builtin.Chart(
            {
              meta = {
                class = "font-scale-body",
                styleSheet = styleutil.makeStyle(
                  {
                    size = {400, 360},
                  }
                ),
              },
              xAxisLabelFormatter = function(value: number): string
                return api.engine.util.chart.getChartLabel(config, math.floor(value), false)
              end,
              yAxisLabelFormatter = function(value: number): string return api.util.formatMoney(math.floor(value)) end,
              xAxisMarkers = lineGroupAccountChart.xMarkers,
              yAxisMarkers = lineGroupAccountChart.yMarkers,
              xAxisMin = -0.5,
              xAxisMax = 6.5,
              yAxisMin = 0,
              yAxisMax = math.max(table.unpack(lineGroupAccountChart.yMarkers)),
              series = chartSeries,
            }
          ),
        },
      }
    )
  end
)

local LineGroupStatChart = react.RegisterRecipe(
  "LineGroupStatChart",
  function(selectedGroupIdState: ReactStateT<integer>): TreeNodeId
    local groupId = selectedGroupIdState:old()
    if groupId == nil or groupId == -1 then
      return nil
    end

    local selectedChart = react.useState("Balance chart")
    local function chartModeButton(chartType: string, iconPath: string): TreeNodeId
      return builtin.ToggleButton(
        {
          meta = {class = "chart-mode", tooltip = chartType},
          content = builtin.ImageView({path = iconPath, scaling = builtin.type.ImageViewScaling.AutoFit}),
          value = selectedChart:old() == chartType and 1 or 0,
          onValueChange = function(_: integer) selectedChart:set(chartType) end,
        }
      )
    end

    return builtin.BoxLayout(
      {
        orientation = builtin.type.Orientation.Vertical,
        children = {
          builtin.Component(
            {
              meta = {class = "actions-top"},
              layout = builtin.BoxLayout(
                {
                  orientation = builtin.type.Orientation.Horizontal,
                  children = {
                    builtin.Component({meta = {class = "horizontal-spacer"}}),
                    chartModeButton(
                      "Balance chart", "bailando_line_group_manager_extension::/gui/icons/balance_chart.tga"
                    ),
                    chartModeButton(
                      "Stacked chart", "bailando_line_group_manager_extension::/gui/icons/stacked_chart.tga"
                    ),
                  },
                }
              ),
            }
          ),
          builtin.Component({meta = {class = "actions-splitter"}}),
          selectedChart:old() == "Balance chart" and LineGroupBalanceChart(groupId) or StackedBalanceChart(groupId),
        },
      }
    )
  end
)

return LineGroupStatChart
