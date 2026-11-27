local finance = require("bailando_line_group_manager_extension/content/gui/utils/finance_util")

local assertions = require("luassert")

describe("formatMoney", function()
  it("formats zero", function()
    assertions.equal("+$0", (finance.formatMoney(0)))
  end)

  it("formats an amount below one thousand", function()
    assertions.equal("+$999", (finance.formatMoney(999)))
  end)

  it("formats an negative amount below one thousand", function()
    assertions.equal("-$999", (finance.formatMoney(-999)))
  end)

  it("formats thousands", function()
    assertions.equal("+$1.0k", (finance.formatMoney(1000)))
  end)

  it("formats milions", function()
    assertions.equal("+$1.00mln", (finance.formatMoney(1000000)))
  end)

  it("formats milions with decimal points", function()
    assertions.equal("+$1.26mln", (finance.formatMoney(1260000)))
  end)

  it("formats negative milions with decimal points", function()
    assertions.equal("-$1.26mln", (finance.formatMoney(-1260000)))
  end)
end)
