// ==UserScript==
// @name         ChessAssist Loader
// @namespace    chessassist-study
// @version      1.0.0
// @description  Carrega a versão atual do ChessAssist Turbo diretamente do GitHub
// @match        https://www.chess.com/*
// @run-at       document-idle
// @grant        none
// @updateURL    https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist-Loader.user.js
// @downloadURL  https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist-Loader.user.js
// ==/UserScript==

(async () => {
    "use strict";
    const url = new URL("https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist-Turbo.user.js");
    url.searchParams.set("t", String(Date.now()));
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 20000);
    try {
        const response = await fetch(url.href, {
            cache: "no-store",
            credentials: "omit",
            signal: controller.signal
        });
        if (!response.ok) throw new Error("HTTP " + response.status);
        const code = await response.text();
        if (!code.startsWith("// ==UserScript==") || !code.includes("// @name         ChessAssist Turbo"))
            throw new Error("Arquivo ChessAssist inesperado.");
        new Function(code + "\n//# sourceURL=ChessAssist-Turbo.js")();
        console.info("[ChessAssist Loader] Versão do GitHub carregada.");
    } catch (error) {
        console.error("[ChessAssist Loader] Falha ao carregar:", error);
    } finally {
        clearTimeout(timeout);
    }
})();
