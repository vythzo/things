-- Jamerson Menu | Carregador de diagnostico (v194 -> v193)
-- Este arquivo nao muda o codigo dos menus; identifica erro real e tenta backup.
local ROOT = "https://raw.githubusercontent.com/vythzo/things/main/eb/"

local function alert(message)
    warn("[Jamerson Loader] " .. tostring(message))
end

local function runVersion(version)
    local url = ROOT .. "menu" .. tostring(version) .. ".lua"
    local downloaded, source = pcall(function()
        return game:HttpGet(url)
    end)

    if not downloaded then
        alert("v" .. version .. " - falha ao baixar: " .. tostring(source))
        return false
    end
    if type(source) ~= "string" or #source < 1000 then
        alert("v" .. version .. " - conteudo vazio ou resposta inesperada.")
        return false
    end

    local compiled, chunk, syntaxError = pcall(loadstring, source)
    if not compiled then
        alert("v" .. version .. " - loadstring falhou: " .. tostring(chunk))
        return false
    end
    if type(chunk) ~= "function" then
        alert("v" .. version .. " - ERRO DE COMPILACAO: " .. tostring(syntaxError))
        return false
    end

    local executed, runtimeError = pcall(chunk)
    if not executed then
        alert("v" .. version .. " - ERRO DE EXECUCAO: " .. tostring(runtimeError))
        return false
    end

    print("[Jamerson Loader] v" .. version .. " carregada.")
    return true
end

if type(loadstring) ~= "function" then
    alert("loadstring indisponivel neste ambiente.")
elseif not runVersion(194) then
    alert("v194 falhou; tentando v193 como recuperacao.")
    if not runVersion(193) then
        alert("As duas versoes falharam. Copie o erro acima no console.")
    end
end
