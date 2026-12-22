
/* =====================================================================
   One look for everything added on top of the island: carved, chunky, outlined.
   Buttons are solid pieces with a lip you can press. Notes are paper. Signs are painted wood.
   This sheet goes last in the page so it wins over the older rules.
   ===================================================================== */
(function(){const st=document.createElement('style');st.textContent=`
.ic{flex:none;vertical-align:-.22em;margin-right:.3em;overflow:visible}
.mu{font-weight:800;letter-spacing:.2px}
.nw{font:400 12px var(--toon);font-style:normal;padding:1px 7px 2px;border-radius:7px;background:#8be36a;color:#0b2a0f;margin-left:4px}
#toast small{font-weight:600;opacity:.85}
#toast{top:calc(176px + env(safe-area-inset-top))!important}

/* ---- the button: one piece, a lip underneath, sinks when pressed ---- */
.jb{position:relative;display:inline-flex;align-items:center;justify-content:center;gap:2px;padding:9px 18px 11px;border-radius:14px;border:2.5px solid #0b1a0f;cursor:pointer;
  font:400 18px/1 var(--toon);letter-spacing:.3px;color:#fff;text-shadow:0 1.5px 0 rgba(0,0,0,.5);white-space:nowrap;
  background:linear-gradient(180deg,#8fe66c 0%,#56c443 50%,#3fa833 51%,#2f8f2a 100%);
  box-shadow:inset 0 2px 0 rgba(255,255,255,.5),inset 0 -3px 0 rgba(0,0,0,.16),0 4px 0 #17451a,0 7px 10px rgba(0,0,0,.35);transition:transform .07s,box-shadow .07s,filter .12s}
.jb:hover{filter:brightness(1.07)}
.jb:active{transform:translateY(3px);box-shadow:inset 0 2px 0 rgba(255,255,255,.5),inset 0 -3px 0 rgba(0,0,0,.16),0 1px 0 #17451a,0 2px 4px rgba(0,0,0,.35)}
.jb:focus-visible,.hudB:focus-visible{outline:3px solid #fff;outline-offset:2px}
.jb.gold{color:#3d2500;text-shadow:0 1px 0 rgba(255,255,255,.55);background:linear-gradient(180deg,#ffe98f 0%,#ffcb34 50%,#f5ac1c 51%,#e09112 100%);box-shadow:inset 0 2px 0 rgba(255,255,255,.7),inset 0 -3px 0 rgba(120,60,0,.2),0 4px 0 #7d4a05,0 7px 10px rgba(0,0,0,.35)}
.jb.gold:active{box-shadow:inset 0 2px 0 rgba(255,255,255,.7),inset 0 -3px 0 rgba(120,60,0,.2),0 1px 0 #7d4a05,0 2px 4px rgba(0,0,0,.35)}
.jb.blue{background:linear-gradient(180deg,#9be2ff 0%,#46b4f2 50%,#2c98de 51%,#1f7fc4 100%);box-shadow:inset 0 2px 0 rgba(255,255,255,.6),inset 0 -3px 0 rgba(0,0,0,.16),0 4px 0 #0d4672,0 7px 10px rgba(0,0,0,.35)}
.jb.blue:active{box-shadow:inset 0 2px 0 rgba(255,255,255,.6),0 1px 0 #0d4672}
.jb.sm{font-size:15px;padding:6px 13px 8px;border-radius:11px}.jb.big{font-size:23px;padding:13px 34px 16px;border-radius:17px}
.jb[disabled],.jb[disabled]:active{cursor:default;transform:none;filter:none;color:#aab6ad;text-shadow:none;background:linear-gradient(180deg,#56635a,#414b45);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 4px 0 #1f2622}
.jb[disabled] .ic{opacity:.55}

/* the shop's buy buttons join the same family */
html body .sb{border:2.5px solid #0b1a0f!important;border-image:none!important;background:linear-gradient(180deg,#ffe98f 0%,#ffcb34 50%,#f5ac1c 51%,#e09112 100%)!important;box-shadow:inset 0 2px 0 rgba(255,255,255,.7),inset 0 -3px 0 rgba(120,60,0,.2),0 4px 0 #7d4a05,0 7px 10px rgba(0,0,0,.35)!important;transition:transform .07s,box-shadow .07s,filter .12s}
html body .sb b{color:#3d2500;-webkit-text-stroke:0;text-shadow:0 1px 0 rgba(255,255,255,.55)}
html body .sb span{color:#5a3400;font-weight:800}
html body .sb:active{transform:translateY(3px);box-shadow:inset 0 2px 0 rgba(255,255,255,.7),0 1px 0 #7d4a05!important}
html body .sb.ten{background:linear-gradient(180deg,#3f7a50,#245a36)!important;box-shadow:inset 0 2px 0 rgba(255,255,255,.22),0 3px 0 #0c2616!important;color:#eafff0!important;font:400 14px var(--toon)!important;padding:5px 10px 7px!important;letter-spacing:.2px;text-shadow:0 1px 0 rgba(0,0,0,.5)}
html body .sb.no,html body .bo.no{filter:none;background:linear-gradient(180deg,#56635a,#414b45)!important;box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 4px 0 #1f2622!important}
html body .sb.no b{color:#c9d2cb;text-shadow:none}html body .sb.no span{color:#ffb3a6}
html body .bo{border:2.5px solid #0b1a0f!important;border-image:none!important;box-shadow:inset 0 2px 0 rgba(255,255,255,.4),inset 0 -3px 0 rgba(0,0,0,.2),0 4px 0 #06140c,0 7px 10px rgba(0,0,0,.35)!important;transition:transform .07s,box-shadow .07s}
html body .bo:active{transform:translateY(3px);box-shadow:inset 0 2px 0 rgba(255,255,255,.4),0 1px 0 #06140c!important}
.stI .ic{margin:0;filter:drop-shadow(0 2px 0 rgba(0,0,0,.35))}
#btnZoom .ic{margin:0}

/* ---- square HUD buttons: Rewards, Home ---- */
.hudB{position:fixed;z-index:4;width:66px;height:66px;padding:0;display:grid;place-items:center;align-content:center;gap:1px;border-radius:17px;border:2.5px solid #0b1a0f;cursor:pointer;color:#f4ecd0;
  background:linear-gradient(180deg,#356a45 0%,#1f4a2e 55%,#173b25 100%);box-shadow:inset 0 2px 0 rgba(255,255,255,.22),inset 0 -3px 0 rgba(0,0,0,.25),0 4px 0 #06140c,0 8px 12px rgba(0,0,0,.4);transition:transform .07s,box-shadow .07s,filter .12s}
.hudB:hover{filter:brightness(1.1)}.hudB:active{transform:translateY(3px);box-shadow:inset 0 2px 0 rgba(255,255,255,.22),0 1px 0 #06140c}
.hudB .ic{margin:0;filter:drop-shadow(0 2px 0 rgba(0,0,0,.4))}
.hudB span{font:400 12.5px/1 var(--toon);letter-spacing:.3px;text-shadow:0 1.5px 0 rgba(0,0,0,.6)}
.hudB kbd{position:absolute;left:-8px;top:-8px;min-width:22px;height:22px;padding:0 5px;border-radius:7px;border:2px solid #0b1a0f;background:#f4ecd0;color:#1c2a17;font:400 13px/18px var(--toon);box-shadow:0 2px 0 #0b1a0f}
.hudB kbd:empty{display:none}body.touch .hudB kbd{display:none}
.hudB u{position:absolute;right:-8px;top:-8px;min-width:22px;height:22px;padding:0 5px;border-radius:11px;border:2px solid #0b1a0f;background:#ff4d4d;color:#fff;font:400 13px/18px var(--toon);text-decoration:none;display:none}
.hudB.dot u{display:block}.hudB.dot{animation:hbNudge 2.4s ease-in-out infinite}@keyframes hbNudge{0%,86%,100%{rotate:0deg}90%{rotate:-5deg}95%{rotate:5deg}}
.hudB i{position:absolute;inset:0;border-radius:14px;background:conic-gradient(rgba(4,12,7,.78) calc(var(--cd,0)*360deg),transparent 0);pointer-events:none}
.hudB em{position:absolute;inset:0;display:grid;place-items:center;font:400 21px var(--toon);font-style:normal;color:#fff;text-shadow:0 2px 0 #0b1a0f;pointer-events:none}
.hudB.cd .ic,.hudB.cd span{opacity:.25}.hudB.off{opacity:.45}
html body #btnHome{right:calc(16px + env(safe-area-inset-right));bottom:calc(96px + env(safe-area-inset-bottom));width:66px;height:66px;display:grid}
#btnRw{right:calc(16px + env(safe-area-inset-right));bottom:calc(176px + env(safe-area-inset-bottom))}
html body.touch #btnHome,body.touch #btnRw{width:56px;height:56px;border-radius:15px;bottom:auto}
html body.touch #btnHome{top:calc(214px + env(safe-area-inset-top))}body.touch #btnRw{top:calc(280px + env(safe-area-inset-top))}
body.touch .hudB .ic{width:26px;height:26px}body.touch .hudB span{font-size:10.5px}
body.bagopen #btnRw,body.bagopen #btnHome,body.bagopen #quest,body.bagopen #feed,body.bagopen #evBar,body.bagopen #boosts{opacity:0;pointer-events:none}

/* ---- event sign and the small boost tags under it ---- */
#evBar{position:fixed;left:50%;top:calc(96px + env(safe-area-inset-top));transform:translateX(-50%);z-index:6;pointer-events:none;display:flex;align-items:center;gap:10px;padding:4px 5px 5px 12px;max-width:96vw;white-space:nowrap;
  border-radius:12px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#27503a,#14301f);box-shadow:inset 0 1.5px 0 rgba(255,255,255,.16),0 3px 0 #06140c,0 6px 12px rgba(0,0,0,.3);font:600 14px var(--ui);color:#cfe0d3}
#evBar b{display:flex;align-items:center;font:400 18px/1 var(--toon);letter-spacing:.4px;color:var(--ec,#f4ecd0);text-shadow:0 1.5px 0 rgba(0,0,0,.6)}#evBar b:empty{display:none}
#evBar i{font-style:normal;overflow:hidden;text-overflow:ellipsis}
#evBar u{text-decoration:none;font:400 15px/1 var(--toon);padding:5px 9px 6px;border-radius:8px;background:#06140c;color:#ffe08a;font-variant-numeric:tabular-nums}
#evBar.live{background:linear-gradient(180deg,color-mix(in srgb,var(--ec) 30%,#1a3a28),#0f2618);box-shadow:inset 0 1.5px 0 rgba(255,255,255,.25),0 3px 0 #06140c,0 0 0 2.5px color-mix(in srgb,var(--ec) 75%,#000),0 8px 14px rgba(0,0,0,.35)}
#boosts{position:fixed;left:50%;top:calc(138px + env(safe-area-inset-top));transform:translateX(-50%);z-index:5;display:flex;gap:6px;pointer-events:none;white-space:nowrap}
#boosts span{display:flex;align-items:center;padding:2px 9px 3px 7px;border-radius:9px;border:2px solid #0b1a0f;background:#1b3d29;color:#e6f2e8;font:700 13px var(--ui);box-shadow:0 2px 0 #06140c}
#boosts b{margin-left:6px;font:400 13px var(--toon);color:#ffe08a;font-variant-numeric:tabular-nums}

/* ---- server feed: quiet strips ---- */
#feed{position:fixed;left:calc(10px + env(safe-area-inset-left));top:calc(150px + env(safe-area-inset-top));z-index:5;pointer-events:none;display:flex;flex-direction:column;align-items:flex-start;gap:5px;max-width:min(280px,40vw)}
#feed div{padding:4px 10px 5px 9px;border-radius:10px;border:2px solid #0b1a0f;background:rgba(15,38,24,.92);box-shadow:inset 4px 0 0 var(--fc,#8be36a);font:600 13px/1.3 var(--ui);color:#e6f2e8;transition:opacity .6s}
#feed div small{color:#a9bfae;font-weight:600;white-space:nowrap}#feed .ic{margin-left:3px}

/* ---- the guide: a field note pinned to the screen ---- */
#quest{position:fixed;right:calc(80px + env(safe-area-inset-right));top:calc(154px + env(safe-area-inset-top));z-index:5;width:min(262px,58vw);padding:10px 13px 11px;pointer-events:none;display:none;rotate:1.2deg;
  border-radius:6px 14px 8px 14px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#fbf2d2,#ecdba6);box-shadow:0 4px 0 #8f7436,0 9px 14px rgba(0,0,0,.35);color:#4b3a18;font:600 13.5px/1.35 var(--ui)}
#quest.on{display:block}
#quest:before{content:'';position:absolute;left:50%;top:-9px;width:15px;height:15px;margin-left:-8px;border-radius:50%;border:2.5px solid #0b1a0f;background:radial-gradient(circle at 35% 30%,#ff8f80,#d9372c)}
#quest.wide{right:auto;top:calc(16px + env(safe-area-inset-top));rotate:.4deg;padding:8px 15px 10px}
#quest h5{display:flex;justify-content:space-between;gap:10px;margin:0 0 1px;font:700 12px var(--ui);color:#8a6d2c}
#quest .rw{display:inline-flex;align-items:center;gap:4px;color:#6b5320}
#quest>b{display:inline-block;margin-right:12px;font:400 20px/1.15 var(--toon);color:#27190a;letter-spacing:.2px}
#quest p{margin:3px 0 0;font-weight:600;font-size:14.5px;line-height:1.35;color:#3d2e12}
#quest kbd{display:inline-block;min-width:20px;padding:0 5px 1px;border-radius:6px;border:2px solid #0b1a0f;background:#fff;color:#16240f;font:400 13px/17px var(--toon);text-align:center;box-shadow:0 2px 0 #0b1a0f}
#quest .go{display:inline-flex;align-items:center;gap:6px;font:400 15px var(--toon);color:#1f6a22;vertical-align:middle}#quest .go span{display:grid;transition:transform .15s linear}#quest .go .ic{margin:0}
#quest .stamp{float:right;rotate:-7deg;padding:2px 9px 3px;border-radius:7px;border:2.5px solid #2f8f2a;color:#2f8f2a;font:400 15px var(--toon);font-style:normal}
body.guide #goal,body.guide #evBar:not(.live){display:none}body.guide #evBar i{display:none}
.tutGlow{animation:tutGlow 1.1s ease-in-out infinite!important}@keyframes tutGlow{50%{box-shadow:0 0 0 5px #ffd640,0 0 22px 8px rgba(255,214,64,.75)}}
#quest.done{animation:qPop .45s}@keyframes qPop{40%{scale:1.07}}

/* ---- the find ---- */
#bigFind{position:fixed;inset:0;z-index:40;pointer-events:none;display:none;flex-direction:column;align-items:center;justify-content:center;text-align:center;gap:8px}
#bigFind.on{display:flex}
#bigFind:before{content:'';position:absolute;inset:0;background:radial-gradient(circle at 50% 46%,var(--bc) 0,transparent 58%);opacity:0;animation:bfFlash 2.6s ease-out forwards}
#bigFind.cine:after{content:'';position:absolute;inset:0;background:#fff;opacity:0;animation:bfWhite .7s ease-out forwards}
#bigFind>*{position:relative}
#bfTier{font:400 clamp(40px,10vw,104px)/1 var(--toon);letter-spacing:clamp(1px,.5vw,5px);color:var(--bc);-webkit-text-stroke:clamp(6px,1.1vw,12px) #0b1a0f;paint-order:stroke fill;text-shadow:0 clamp(4px,.7vw,8px) 0 #0b1a0f;animation:bfStamp .45s cubic-bezier(.2,1.6,.4,1) both}
#bfTier.r7{background:none;-webkit-text-fill-color:currentColor;color:#ff7ad9}
#bfName{font:400 clamp(19px,3.600vw,34px) var(--toon);color:#fff;-webkit-text-stroke:5px #0b1a0f;paint-order:stroke fill;animation:bfUp .4s .25s both}
#bfName .mu,#bfName span{-webkit-text-stroke:5px #0b1a0f;paint-order:stroke fill}
#bfOdds{display:flex;flex-direction:column;align-items:center;gap:3px;padding:6px 18px 8px;border-radius:13px;border:2.5px solid #0b1a0f;background:#fbf2d2;color:#27190a;font:400 clamp(17px,2.800vw,26px) var(--toon);box-shadow:0 4px 0 #8f7436;font-variant-numeric:tabular-nums;animation:bfUp .4s .45s both}
#bfOdds small{font:700 13px var(--ui);color:#6b5320}#bfOdds:empty{display:none}
#bfNew{font:400 15px var(--toon);color:#0b2a0f;background:#8be36a;border:2.5px solid #0b1a0f;padding:3px 13px 4px;border-radius:10px;animation:bfUp .4s .6s both}
@keyframes bfFlash{0%{opacity:.8}100%{opacity:0}}@keyframes bfWhite{0%{opacity:.9}100%{opacity:0}}@keyframes bfStamp{0%{transform:scale(3);opacity:0}100%{transform:scale(1);opacity:1}}@keyframes bfUp{from{opacity:0;transform:translateY(10px)}}

/* ---- Index header ---- */
#ixHead{display:grid;gap:9px;margin-bottom:12px}
#ixHead .ttl{display:flex;flex-wrap:wrap;align-items:baseline;gap:4px 14px;padding:11px 14px 12px;border-radius:14px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#fbf2d2,#ecdba6);box-shadow:0 4px 0 #8f7436;color:#4b3a18}
#ixHead .ttl>b{font:400 23px var(--toon);color:#27190a}#ixHead .ttl span{font:600 14px var(--ui)}#ixHead .ttl span b{font-weight:800;color:#27190a}
#ixHead .ttl em{display:flex;align-items:center;font:400 15px var(--toon);font-style:normal;color:#1f6a22}
#ixHead .tr{display:grid;grid-template-columns:96px 1fr auto;align-items:center;gap:10px;font:700 14px var(--ui)}
#ixHead .tr .bar{height:14px;border-radius:8px;border:2px solid #0b1a0f;background:#0b2014;overflow:hidden}#ixHead .tr .bar u{display:block;height:100%;background:var(--rc);box-shadow:inset 0 3px 0 rgba(255,255,255,.35)}
#ixHead .tr small{display:flex;align-items:center;gap:3px;font:600 12.5px var(--ui);color:#a9bfae;white-space:nowrap}
.sp .vr{grid-column:2/-1;display:flex;flex-wrap:wrap;gap:4px;margin-top:3px}
.sp .vr i{font:700 11.5px var(--ui);font-style:normal;padding:1px 8px 2px;border-radius:7px;border:2px solid rgba(255,255,255,.14);color:#7f9486}
.sp .vr i.on{border-color:#0b1a0f;background:var(--c);color:#0b1a0f;box-shadow:0 2px 0 #0b1a0f}

/* ---- Rewards ---- */
#rw{position:fixed;inset:0;z-index:45;display:none;align-items:center;justify-content:center;background:rgba(3,12,7,.6)}
#rw.open{display:flex}
#rwBox{width:min(740px,97vw);max-height:min(90vh,740px);display:flex;flex-direction:column;border:14px solid transparent;border-image:var(--vineFrame) 24 / 24px / 8px round;border-radius:18px;
  background:linear-gradient(180deg,#14402a,#0b2416) padding-box;color:#e6f2e8;font:600 15px/1.4 var(--ui);animation:rwIn .16s ease-out}
@keyframes rwIn{from{transform:scale(.96);opacity:0}}
#rwTop{display:flex;align-items:center;gap:12px;padding:10px 12px 10px 16px}
#rwTop h2{margin:0;flex:1;font:700 31px/1 var(--title);letter-spacing:1px;color:#ffd866;text-shadow:0 2px 0 #3a2300}
#rwTop .bal .ic{width:22px;height:22px}#rwTop .bal{display:flex;align-items:center;padding:4px 13px 5px 9px;border-radius:11px;border:2.5px solid #0b1a0f;background:#0b2014;font:400 19px var(--toon);color:#d5f0ff}
#rwTabs{padding:0 14px;gap:10px}#rwTabs button{position:relative;letter-spacing:.5px;text-transform:none;font:400 16px var(--toon);padding:8px 4px 10px;cursor:pointer}
#rwTabs button.dot:after{content:'';position:absolute;right:-3px;top:-5px;width:11px;height:11px;border-radius:50%;border:2px solid #0b1a0f;background:#ff4d4d}
#rwBody{padding:14px 16px 18px;overflow-y:auto;min-height:290px}
#rwBody h3{margin:0 0 2px;font:400 22px var(--toon);color:#fff;letter-spacing:.2px}#rwBody p{margin:0 0 13px;color:#a9bfae;max-width:60ch}
.rwGrid{display:grid;grid-template-columns:repeat(7,1fr);gap:10px}.rwGrid.g4{grid-template-columns:repeat(4,1fr)}
.rwC{position:relative;display:flex;flex-direction:column;align-items:center;gap:4px;padding:9px 6px 11px;border-radius:14px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#235238,#173b27);box-shadow:inset 0 2px 0 rgba(255,255,255,.14),0 4px 0 #06140c;text-align:center}
.rwC small{font:700 12.5px var(--ui);color:#a9bfae}.rwC .ic{margin:2px 0;filter:drop-shadow(0 2px 0 rgba(0,0,0,.35))}
.rwC b{font:400 14px/1.15 var(--toon);color:#f4ecd0;letter-spacing:.2px}.rwC em{font:600 12.5px var(--ui);font-style:normal;color:#8fa697}
.rwC .jb{margin-top:4px}
.rwC.top{background:linear-gradient(180deg,#5a4a1c,#3a2f12)}
.rwC.now{background:linear-gradient(180deg,#fbf2d2,#ecdba6);box-shadow:0 4px 0 #8f7436;translate:0 -3px}.rwC.now small{color:#8a6d2c}.rwC.now b{color:#27190a}
.rwC.got{opacity:.5}.rwC.got:after{content:'';position:absolute;right:-7px;top:-7px;width:22px;height:22px;border-radius:50%;border:2.5px solid #0b1a0f;background:#8be36a url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'%3E%3Cpath d='M7 17l6 6L25 9' fill='none' stroke='%230b1a0f' stroke-width='5' stroke-linecap='round' stroke-linejoin='round'/%3E%3C/svg%3E") center/14px no-repeat}
#rwCode{display:flex;align-items:center;gap:10px;margin-top:18px;padding-top:14px;border-top:2px dashed rgba(255,255,255,.14)}
#rwCode span{font:400 16px var(--toon);color:#f4ecd0;white-space:nowrap}
#rwCode input{flex:1;min-width:0;padding:8px 12px;border-radius:11px;border:2.5px solid #0b1a0f;background:#0b2014;color:#fff;font:700 16px var(--ui);letter-spacing:1px;text-transform:uppercase;box-shadow:inset 0 3px 0 rgba(0,0,0,.35)}
#rwCode input::placeholder{text-transform:none;letter-spacing:0;color:#6f8676;font-weight:600}#rwCode input:focus{outline:3px solid #ffd866;outline-offset:1px}
.rwCmp{display:flex;align-items:center;justify-content:center;gap:16px;margin:4px 0 14px}.rwCmp>.ic{rotate:90deg;margin:0}
.rwCmp div{min-width:150px;padding:9px 16px 11px;border-radius:14px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#235238,#173b27);box-shadow:0 4px 0 #06140c;text-align:center}
.rwCmp small{display:block;font:700 13px var(--ui);color:#a9bfae}.rwCmp b{display:block;font:400 34px/1.1 var(--toon);color:#f4ecd0}.rwCmp i{display:block;font:700 13px var(--ui);font-style:normal;color:#6b5320}
.rwCmp .to{background:linear-gradient(180deg,#fbf2d2,#ecdba6);box-shadow:0 4px 0 #8f7436}.rwCmp .to small{color:#8a6d2c}.rwCmp .to b{color:#27190a}
.rwBar{position:relative;height:26px;border-radius:13px;border:2.5px solid #0b1a0f;background:#0b2014;overflow:hidden}
.rwBar u{display:block;height:100%;background:linear-gradient(180deg,#ffe98f,#f5ac1c);box-shadow:inset 0 3px 0 rgba(255,255,255,.45)}
.rwBar span{position:absolute;inset:0;display:grid;place-items:center;font:400 14px var(--toon);color:#fff;text-shadow:0 1.5px 0 #0b1a0f,0 0 4px #0b1a0f}
.rwList{margin:13px 0 16px;padding:0;list-style:none;display:grid;gap:6px;max-width:62ch}
.rwList li{position:relative;padding-left:26px;color:#d6e6da}.rwList li:before{content:'';position:absolute;left:2px;top:.28em;width:14px;height:14px;border-radius:50%;border:2px solid #0b1a0f;background:#8be36a}
.rwList li.lose:before{background:#ff7a6a}
.rwRow{display:grid;grid-template-columns:auto 1fr auto;gap:13px;align-items:center;padding:9px 11px 10px;border-radius:14px;border:2.5px solid #0b1a0f;background:linear-gradient(180deg,#235238,#173b27);box-shadow:inset 0 2px 0 rgba(255,255,255,.12),0 4px 0 #06140c;margin-bottom:11px}
.rwRow .tile{width:56px;height:56px;display:grid;place-items:center;border-radius:13px;border:2.5px solid #0b1a0f;background:#0f2a1b}.rwRow .tile .ic{margin:0}
.rwRow strong{display:block;font:400 18px var(--toon);color:#fff;letter-spacing:.2px}.rwRow strong em{font:700 13px var(--ui);font-style:normal;color:#ffe08a;margin-left:6px}
.rwRow span{color:#a9bfae}.rwRow .btns{display:flex;gap:8px}

@media(max-width:560px){
  #evBar i{display:none}#boosts{top:calc(134px + env(safe-area-inset-top))}#boosts span{font-size:11.5px;padding:1px 7px 2px 5px}
  #quest{right:auto;left:calc(12px + env(safe-area-inset-left));top:calc(150px + env(safe-area-inset-top));width:min(296px,74vw);padding:8px 11px 9px}#quest>b{font-size:17px}#quest p{font-size:13px}
  #feed{top:calc(288px + env(safe-area-inset-top));max-width:58vw}#feed div:nth-last-child(n+3){display:none}
  #toast{top:calc(372px + env(safe-area-inset-top))!important}
  #rwBox{border-width:10px}#rwTop h2{font-size:25px}#rwTabs{gap:5px;padding:0 6px}#rwTabs button{font-size:13.5px}#rwBody{padding:12px 10px 16px}
  .rwGrid,.rwGrid.g4{grid-template-columns:repeat(4,1fr);gap:7px}.rwC b{font-size:12.5px}.rwC .ic{width:30px;height:30px}.rwCmp{gap:8px}.rwCmp div{min-width:0;flex:1;padding:8px 6px 10px}.rwCmp b{font-size:27px}
  .rwRow{grid-template-columns:auto 1fr;gap:9px}.rwRow .btns{grid-column:1/-1;justify-content:flex-end}.rwRow .tile{width:46px;height:46px}
  #rwCode{flex-wrap:wrap}#ixHead .tr{grid-template-columns:76px 1fr;row-gap:2px}#ixHead .tr>:last-child{grid-column:1/-1;justify-self:end}}
@media(prefers-reduced-motion:reduce){.hudB.dot,#rwBox,#quest.done{animation:none}}`;
  document.body.appendChild(st);})();
