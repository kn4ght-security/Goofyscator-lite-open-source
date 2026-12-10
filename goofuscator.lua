--[[
  goofuscator remake aligned to real v14.1 print('t') sample structure.
  2-line output, alphabet payload, state-table bootstrap, stdlib AT.
  Not the official product.
]]

local goof = {}

local function seed_rng(seed)
  seed = tonumber(seed) or (os.time() % 2147483647)
  if seed <= 0 then seed = 1 end
  math.randomseed(seed)
  for _ = 1, 24 do math.random() end
  return seed
end

local function bxor(a, b)
  local r, p = 0, 1
  a, b = a % 256, b % 256
  while a > 0 or b > 0 do
    local x, y = a % 2, b % 2
    if x ~= y then r = r + p end
    a, b, p = (a - x) / 2, (b - y) / 2, p * 2
  end
  return r
end

local function rn(n)
  n = n or 2
  local t = {}
  for i = 1, n do t[i] = string.char(math.random(97, 122)) end
  return table.concat(t) .. tostring(math.random(10, 99))
end

local function expand_macros(src)
  src = src:gsub("GUF_CFF%s*(%b())", function(p) return "(" .. p:sub(2, -2) .. ")" end)
  src = src:gsub("GUF_ASSUME%s*(%b())", function(p)
    local ins = p:sub(2, -2)
    return "(" .. (ins:match("^(.-),") or ins):match("^%s*(.-)%s*$") .. ")"
  end)
  src = src:gsub("GUF_EXPECT%s*(%b())", function(p)
    local ins = p:sub(2, -2)
    return "(" .. (ins:match("^(.-),") or ins):match("^%s*(.-)%s*$") .. ")"
  end)
  return src
end

local function mk_alpha()
  local chars = {}
  for c = 33, 126 do
    local ch = string.char(c)
    if ch ~= "[" and ch ~= "]" and ch ~= "\\" then chars[#chars + 1] = ch end
  end
  for i = #chars, 2, -1 do
    local j = math.random(i)
    chars[i], chars[j] = chars[j], chars[i]
  end
  return table.concat(chars)
end

local function encode_alpha(src, alpha, key)
  local n = #alpha
  local out = {}
  for i = 1, #src do
    local b = string.byte(src, i)
    b = bxor(b, key[((i - 1) % #key) + 1])
    b = bxor(b, (i * 19 + 7) % 256)
    local hi = math.floor(b / n) % n
    local lo = b % n
    out[#out + 1] = alpha:sub(hi + 1, hi + 1)
    out[#out + 1] = alpha:sub(lo + 1, lo + 1)
  end
  return table.concat(out)
end

-- Build dense fake alphabet "noise" blob (sample embeds huge alphabet-like string early)
local function dense_alpha_noise(nbytes)
  local t = {}
  for i = 1, nbytes do
    local c = math.random(33, 126)
    if c == 91 or c == 93 or c == 92 then c = 65 end -- avoid [ ] \
    t[i] = string.char(c)
  end
  return table.concat(t)
end

local function at_block()
  return [[local _slc=false;local function _fsl()error("runtime error-1501",0)end;local function _frv()error("runtime error-1301",0)end;
local function _check_std()
if _slc then _fsl() end;_slc=true;
local nfs={error,pcall,math.floor,getmetatable,select,rawget,xpcall,tostring,rawequal,tonumber,type};
local di=debug and debug.info;local dg=debug and debug.getinfo;
for i=1,#nfs do local f=nfs[i];if type(f)~="function" then _fsl() end;
if di then local ok,s=pcall(di,f,"s");if not ok or s~="[C]" then _fsl() end
elseif dg then local ok,info=pcall(dg,f,"S");if not ok or type(info)~="table" or info.what~="C" then _fsl() end end end;
local o1,o2={},{};local tt=setmetatable({[o1]=o2},{__index=function()return o1 end});
if type(o1)~="table" or type(false)~="boolean" or type(0)~="number" or not rawequal(o1,o1) or rawequal(o1,o2)
or rawget(tt,o1)~=o2 or rawget(tt,1)~=nil or tt[1]~=o1 or type(getmetatable(tt))~="table"
or tonumber(" -23 ")~=-23 or tonumber("not-a-number")~=nil or math.floor(-1.25)~=-2 or select("#",nil,false,nil)~=3 then _fsl() end;
local ok,a,b=pcall(function()return o1,nil end);if not ok or not rawequal(a,o1) or b~=nil then _fsl() end;
local ok2,er=pcall(function()error(o1,0)end);if ok2 or not rawequal(er,o1) then _fsl() end;return 10437774 end;
local _mk=_check_std();]]
end

function goof.obfuscate(src, opts)
  opts = opts or {}
  local tier = opts.tier or "tiger"
  local seed = seed_rng(opts.seed)
  local use_at = opts.antitamper ~= false
  src = expand_macros(src)

  -- size bands from real v14.1 print('t') (~127KB) and sample macros
  local noise, klen, sm_states, elseif_ops
  if tier == "cat" then
    noise, klen, sm_states, elseif_ops = 70000, 24, 40, 80
  elseif tier == "fox" then
    noise, klen, sm_states, elseif_ops = 90000, 32, 55, 110
  else
    noise, klen, sm_states, elseif_ops = 105000, 40, 70, 130
  end

  local alpha = mk_alpha()
  local key = {}
  for i = 1, klen do key[i] = math.random(1, 255) end
  local payload = encode_alpha(src, alpha, key)
  local noise_blob = dense_alpha_noise(noise)

  -- random state ids for table-style SM (like sample N={ [78927]={46925,function()...} })
  local states = {}
  local used_s = {}
  local function st()
    local s
    repeat s = math.random(1000, 99999) until not used_s[s]
    used_s[s] = true
    return s
  end
  for i = 1, sm_states do states[i] = st() end
  local start_s, end_s = states[1], states[#states]
  local start_chk, end_chk = st(), st()

  local A, P, K, X, D, R = rn(1), rn(1), rn(1), rn(1), rn(1), rn(1)
  local lerr = rn(1) -- fail fn name

  local parts = {}
  -- env like sample: local z=getfenv and getfenv()or _ENV or _G
  parts[#parts+1] = "local z=getfenv and getfenv()or _ENV or _G;"
  -- alphabet noise string (sample style long local r="...")
  parts[#parts+1] = "local r=" .. string.format("%q", noise_blob) .. ";"
  if use_at then parts[#parts+1] = at_block() end

  -- decode alphabet + key + payload
  parts[#parts+1] = "local " .. A .. "=" .. string.format("%q", alpha) .. ";"
  parts[#parts+1] = "local " .. P .. "=" .. string.format("%q", payload) .. ";"
  parts[#parts+1] = "local " .. K .. "={" .. table.concat(key, ",") .. "};"
  parts[#parts+1] = "local function " .. lerr .. "()error(\"runtime error-1202\",0)end;"
  parts[#parts+1] = [[local function bx(a,b)local r,p=0,1;a,b=a%256,b%256;while a>0 or b>0 do local x,y=a%2,b%2;if x~=y then r=r+p end;a,b,p=(a-x)/2,(b-y)/2,p*2 end;return r end;]]
  parts[#parts+1] = "local " .. D .. "={};local idx=1;local n=#" .. A .. ";"
  parts[#parts+1] = "for i=1,#" .. P .. ",2 do local hi,lo;"
  parts[#parts+1] = "for zz=1,n do if " .. A .. ":sub(zz,zz)==" .. P .. ":sub(i,i) then hi=zz-1 break end end;"
  parts[#parts+1] = "for zz=1,n do if " .. A .. ":sub(zz,zz)==" .. P .. ":sub(i+1,i+1) then lo=zz-1 break end end;"
  parts[#parts+1] = "local b=hi*n+lo;b=bx(b," .. K .. "[(idx-1)%#" .. K .. "+1]);b=bx(b,(idx*19+7)%256);"
  parts[#parts+1] = D .. "[idx]=string.char(b);idx=idx+1;end;"
  parts[#parts+1] = "local _src=table.concat(" .. D .. ");"

  -- dense elseif op ladder (sample has ~113 elseif)
  parts[#parts+1] = "local function " .. X .. "(B,N)"
  parts[#parts+1] = "local w;if B==0 then w=function()end;"
  for i = 1, elseif_ops do
    local code = math.random(1, 250)
    local a, b = math.random(1, 99999), math.random(1, 99999)
    parts[#parts+1] = string.format("elseif B==%d then local a,b=%d,%d;w=function(h)return a+b+(h or 0)end;", code, a, b)
  end
  parts[#parts+1] = "else w=function()end;end;return w;end;"

  -- state table bootstrap like sample
  parts[#parts+1] = "local N={"
  for i = 1, #states - 1 do
    local cur, nxt = states[i], states[i + 1]
    local chk = st()
    if i == 1 then
      parts[#parts+1] = string.format("[%d]={%d,function()return %d,%d;end},", cur, start_chk, nxt, st())
    else
      parts[#parts+1] = string.format("[%d]={%d,function()return %d,%d;end},", cur, chk, nxt, st())
    end
  end
  parts[#parts+1] = string.format("[%d]={%d,function()return %d,%d;end}", end_s, end_chk, end_s, end_chk)
  parts[#parts+1] = "};"
  -- fix first state check value - use consistent
  -- run SM
  parts[#parts+1] = string.format("local E,h=%d,%d;", start_s, start_chk)
  parts[#parts+1] = string.format("while E~=%d do local N=N[E];if not N then %s() end;E,h=N[2]();end;", end_s, lerr)

  -- load and bind runner
  parts[#parts+1] = "local _fn=assert((loadstring or load)(_src));"
  parts[#parts+1] = "local _RUN=function(...)return _fn(...)end;"

  local body = table.concat(parts)

  -- short bootstrap string like sample `".#$)!)',!'$`
  local short = {}
  for i = 1, 12 do
    local c = string.char(math.random(33, 126))
    short[i] = (c ~= "[" and c ~= "]" and c ~= "\\") and c or "*"
  end
  short = table.concat(short)

  local arg = rn(1)
  -- Match sample tail: ARG=function()return ... end;return"";end)and ARG;end)()();
  local code = ("return(function(" .. arg .. ")return([[" .. short .. "]]):gsub(\".+\",function(l)"
    .. body
    .. arg .. "=_RUN;return\"\";end)and " .. arg .. ";end)()();")
  code = code:gsub("\r", ""):gsub("\n", " ")
  local out = "-- Protected by goofyscator v14.1 >> https://goofyscator.lua.cz/\n" .. code
  return out, { seed = seed, tier = tier, size = #out }
end

local function main(argv)
  local input, output, tier, seed = nil, nil, "tiger", nil
  for i = 1, #argv do
    local a = argv[i]
    if a:sub(1, 7) == "--tier=" then tier = a:sub(8)
    elseif a:sub(1, 7) == "--seed=" then seed = tonumber(a:sub(8))
    elseif not input then input = a
    else output = a end
  end
  if not input then
    io.stderr:write("Usage: lua goofuscator.lua input.lua [out.lua] [--tier=cat|fox|tiger] [--seed=N]\n")
    os.exit(1)
  end
  local src = assert(io.open(input, "rb")):read("*a")
  local out, meta = goof.obfuscate(src, { tier = tier, seed = seed })
  output = output or (input:gsub("%.lua$", "") .. ".obf.lua")
  assert(io.open(output, "wb")):write(out):close()
  io.stderr:write(string.format("goofuscator: tier=%s seed=%s %d bytes (%.1fKB) lines=2 -> %s\n",
    meta.tier, tostring(meta.seed), meta.size, meta.size / 1024, output))
end

if arg and arg[1] then main(arg) end
return goof
