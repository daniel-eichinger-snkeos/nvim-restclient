local client = require("restclient.client")

local function args_for(headers)
  return client._build_args(
    { method = "GET", url = "https://example.com", headers = headers },
    "h",
    "b",
    1000,
    false
  )
end

local function index_of(list, value)
  for i, v in ipairs(list) do
    if v == value then
      return i
    end
  end
  return nil
end

describe("restclient.client", function()
  describe("basic auth", function()
    it("converts `Basic id:secret` to -u", function()
      local args = args_for({ { name = "Authorization", value = "Basic id:secret" } })
      local i = index_of(args, "-u")
      assert.is_truthy(i)
      assert.are.equal("id:secret", args[i + 1])
      assert.is_nil(index_of(args, "-H"))
    end)

    it("converts `Basic id secret` to -u id:secret", function()
      local args = args_for({ { name = "Authorization", value = "Basic id secret" } })
      local i = index_of(args, "-u")
      assert.is_truthy(i)
      assert.are.equal("id:secret", args[i + 1])
      assert.is_nil(index_of(args, "-H"))
    end)

    it("splits on the first colon so passwords may contain colons", function()
      assert.are.equal(
        "id:se:cr:et",
        client._basic_credentials({ name = "Authorization", value = "Basic id:se:cr:et" })
      )
    end)

    it("passes already-encoded values through unchanged", function()
      local args = args_for({ { name = "Authorization", value = "Basic aWQ6c2VjcmV0" } })
      local i = index_of(args, "-H")
      assert.is_truthy(i)
      assert.are.equal("Authorization: Basic aWQ6c2VjcmV0", args[i + 1])
      assert.is_nil(index_of(args, "-u"))
    end)

    it("leaves other headers unchanged", function()
      local args = args_for({
        { name = "Authorization", value = "Bearer abc:def" },
        { name = "Accept", value = "application/json" },
      })
      assert.is_nil(index_of(args, "-u"))
      assert.is_truthy(index_of(args, "Authorization: Bearer abc:def"))
      assert.is_truthy(index_of(args, "Accept: application/json"))
    end)

    it("matches the header name case-insensitively", function()
      local args = args_for({ { name = "authorization", value = "Basic id:secret" } })
      local i = index_of(args, "-u")
      assert.is_truthy(i)
      assert.are.equal("id:secret", args[i + 1])
    end)
  end)
end)
