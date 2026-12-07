// ==UserScript==
// @name         ChessAssist Loader
// @namespace    chessassist-study
// @version      1.1.2
// @description  Carrega ChessAssist Turbo e integra a Groq com armazenamento do Tampermonkey
// @match        https://www.chess.com/*
// @run-at       document-idle
// @grant        unsafeWindow
// @grant        GM_getValue
// @grant        GM_setValue
// @grant        GM_deleteValue
// @grant        GM_registerMenuCommand
// @grant        GM_xmlhttpRequest
// @connect      api.groq.com
// @connect      raw.githubusercontent.com
// @updateURL    https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist-Loader.user.js
// @downloadURL  https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist-Loader.user.js
// ==/UserScript==

(async () => {
    "use strict";
    const KEY="chessAssistGroqKey";
    GM_registerMenuCommand("Smart Coach — configurar chave Groq",()=>{
        const key=prompt("Cole sua chave da Groq (gsk_...). Ela será salva no armazenamento do Tampermonkey, não no site.");
        if(key===null)return;
        const k=key.trim();
        if(!/^gsk_[A-Za-z0-9_-]{20,200}$/.test(k)){alert("Formato de chave Groq inválido.");return;}
        GM_setValue(KEY,k);
        alert("Chave salva. Abra a aba Treino e ative o Smart Coach.");
    });
    GM_registerMenuCommand("Smart Coach — remover chave Groq",()=>{
        if(confirm("Remover a chave da Groq deste Tampermonkey?"))GM_deleteValue(KEY);
    });
    let loadedVersion="aguardando",busy=false,lastCall=0;
    GM_registerMenuCommand("ChessAssist — versão carregada",()=>alert("Loader 1.1.2 · Turbo "+loadedVersion));
    async function fetchLatest(){
        const url="https://raw.githubusercontent.com/vythzo/things/main/chess/ChessAssist-Turbo.user.js?t="+Date.now();
        const code=await new Promise((resolve,reject)=>GM_xmlhttpRequest({
            method:"GET",url,anonymous:true,nocache:true,revalidate:true,timeout:20000,
            headers:{"Cache-Control":"no-cache, no-store","Pragma":"no-cache"},
            onload:r=>r.status===200?resolve(r.responseText):reject(Error("HTTP "+r.status)),
            onerror:()=>reject(Error("Falha ao acessar GitHub")),
            ontimeout:()=>reject(Error("Tempo limite do GitHub"))
        }));
        if (!code.startsWith("// ==UserScript==") || !code.includes("// @name         ChessAssist Turbo"))
            throw Error("Arquivo ChessAssist inesperado.");
        return code;
    }
    const transport=Object.freeze({
        async checkUpdate(){
            const code=await fetchLatest();
            return code.match(/^\/\/\s*@version\s+([^\s]+)/m)?.[1]||"desconhecida";
        },
        hasKey(){return Boolean(GM_getValue(KEY,""));},
        async complete(messages){
            if(busy||Date.now()-lastCall<2500)throw Error("Aguarde alguns segundos antes de perguntar novamente.");
            const key=GM_getValue(KEY,"");
            if(!key)throw Error("Configure a chave Groq no Tampermonkey.");
            if(!Array.isArray(messages)||messages.length>10)throw Error("Mensagem inválida.");
            const clean=messages.map(m=>({role:["system","user","assistant"].includes(m.role)?m.role:"user",content:String(m.content||"").slice(0,14000)}));
            busy=true;lastCall=Date.now();
            try {
                return await new Promise((resolve,reject)=>{
                    GM_xmlhttpRequest({
                        method:"POST",url:"https://api.groq.com/openai/v1/chat/completions",
                        headers:{"Authorization":"Bearer "+key,"Content-Type":"application/json"},
                        data:JSON.stringify({model:"openai/gpt-oss-120b",messages:clean,reasoning_effort:"low",max_completion_tokens:1400,temperature:0.6}),
                        anonymous:true,timeout:35000,redirect:"error",
                        onload:r=>{
                            if(r.status!==200){reject(Error(({401:"Chave inválida",403:"Acesso negado pela Groq",429:"Limite de uso da Groq atingido",400:"Solicitação recusada pela Groq"})[r.status]||"Erro Groq HTTP "+r.status));return;}
                            try{const answer=JSON.parse(r.responseText)?.choices?.[0]?.message?.content;if(typeof answer!=="string"||!answer.trim())throw Error("Resposta vazia da Groq");resolve(answer.trim().slice(0,6000));}
                            catch(e){reject(Error("Resposta inválida ou vazia da Groq."));}
                        },
                        onerror:()=>reject(Error("Não foi possível conectar à Groq")),
                        ontimeout:()=>reject(Error("A Groq demorou demais para responder")),
                        onabort:()=>reject(Error("Solicitação cancelada"))
                    });
                });
            }finally{busy=false;}
        }
    });
    try {
        const code=await fetchLatest();
        // Keep the key and the GM APIs in this loader; expose only the limited transport.
        new Function("window","document","coachTransport",code+"\n//# sourceURL=ChessAssist-Turbo.js")(unsafeWindow,unsafeWindow.document,transport);
        loadedVersion=code.match(/^\/\/\s*@version\s+([^\s]+)/m)?.[1]||"desconhecida";
        console.info("[ChessAssist Loader] Turbo "+loadedVersion+" carregado.");
    } catch (error) {
        loadedVersion="erro: "+String(error?.message||error);console.error("[ChessAssist Loader] Falha ao carregar:",error);
    }
})();
