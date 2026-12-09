/* Fimathe XAU Auto Dashboard — demo-only client. No broker/API connectivity. */
const $ = (id) => document.getElementById(id);
const STORE = 'fimathe.dashboard.demo.v2';
const defaults = {risk:'0.5', dailyLimit:'1.5', maxTrades:'2', spread:'20', robotOn:false, emergency:false, events:[]};
let state = {...defaults};
try { state = {...defaults, ...JSON.parse(localStorage.getItem(STORE) || '{}')}; } catch {}
const stamp = () => new Date().toLocaleString('pt-BR');
function persist(){ try { localStorage.setItem(STORE, JSON.stringify(state)); } catch {} }
function log(message){ state.events.unshift({at:stamp(), message}); state.events=state.events.slice(0,12); persist(); renderEvents(); }
function renderEvents(){ const el=$('demoEvents'); if(!el)return; el.innerHTML=''; if(!state.events.length){el.textContent='Nenhuma ação nesta sessão.';return;} state.events.forEach(e=>{const row=document.createElement('div');row.className='history-row';const left=document.createElement('div');const b=document.createElement('b');b.textContent=e.message;const small=document.createElement('small');small.textContent=e.at;left.append(b,small);row.append(left);el.append(row);}); }
function setRobotState(on, record=true){ state.robotOn=!!on && !state.emergency; $('robot-chip').textContent=state.robotOn?'SIMULADO · ON':'SIMULADO · OFF'; $('robot-chip').className='status-chip '+(state.robotOn?'active':'stopped'); $('robot-orb').classList.toggle('on',state.robotOn); $('robot-orb').querySelector('span').textContent=state.robotOn?'ON':'OFF'; $('robot-state-title').textContent=state.robotOn?'Robô ativo (simulação)':'Robô pausado'; $('robot-state-desc').textContent=state.robotOn?'Estado local de demonstração. Nenhuma ordem será enviada.':'Controle demonstrativo. Nenhuma ordem será enviada.'; $('toggleRobot').textContent=state.robotOn?'Desligar (simulação)':'Ligar (simulação)'; $('toggleRobot').disabled=state.emergency; $('toggleRobot').style.opacity=state.emergency?'.5':'1'; $('stopBtn').disabled=state.emergency; $('stopBtn').textContent=state.emergency?'STOP ATIVADO · DEMO':'■ EMERGENCY STOP · DEMO'; if(record) {persist();log(state.robotOn?'Robô ligado na simulação':'Robô desligado na simulação');} }
$('risk').value=state.risk; $('dailyLimit').value=state.dailyLimit; $('maxTrades').value=state.maxTrades; $('spread').value=state.spread;
$('toggleRobot').addEventListener('click',()=>setRobotState(!state.robotOn));
$('stopBtn').addEventListener('click',()=>{state.emergency=true;state.robotOn=false;persist();setRobotState(false,false);log('Emergency stop local ativado — sem efeito no MT5');alert('STOP demonstrativo ativado. Isto NÃO pausa o MT5 nem fecha ordens reais.');});
$('saveRisk').addEventListener('click',()=>{const risk=Number($('risk').value),limit=Number($('dailyLimit').value),trades=Number($('maxTrades').value);if(!Number.isFinite(risk)||risk<0.1||risk>3||!Number.isFinite(limit)||limit<0.1||limit>5||!Number.isInteger(trades)||trades<1||trades>10){$('saveStatus').textContent='Valores inválidos. Risco 0,1–3%; limite 0,1–5%; trades 1–10.';$('saveStatus').style.color='var(--red)';return;}state.risk=String(risk);state.dailyLimit=String(limit);state.maxTrades=String(trades);state.spread=$('spread').value;persist();$('saveStatus').textContent='Configurações salvas neste navegador (demo).';$('saveStatus').style.color='var(--green)';log('Configurações de risco demo salvas');});
$('lastUpdated').textContent='Atualizado: '+stamp();
if($('demoEvents')) renderEvents();
setRobotState(state.robotOn,false);
if('serviceWorker' in navigator && location.protocol.startsWith('http')) navigator.serviceWorker.register('./sw.js').catch(()=>{});
