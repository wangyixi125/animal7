<!DOCTYPE html>
<html lang="zh">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>动物塑人格测试（终极版）</title>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
body{font-family:-apple-system,BlinkMacSystemFont,"PingFang SC","Microsoft YaHei",sans-serif;background:#111;color:#fff;padding:20px;max-width:700px;margin:auto;}
h1{text-align:center;margin-bottom:30px;color:#ffa500;}
.question{margin-bottom:25px;}
label{display:block;padding:6px 10px;margin:4px 0;border-radius:6px;background:rgba(255,255,255,0.05);cursor:pointer;transition:0.2s;}
label:hover{background:rgba(255,255,255,0.15);}
input[type="radio"]{margin-right:8px;}
button{width:100%;padding:12px;margin-top:15px;background:linear-gradient(90deg,#ff6b6b,#ffa500);border:none;color:#fff;font-size:16px;border-radius:12px;cursor:pointer;transition:0.3s;}
button:hover{background:linear-gradient(90deg,#ffa500,#ff6b6b);}
canvas{max-width:100%;aspect-ratio:1/1;}
.result{display:none;margin-top:30px;padding:15px;border-radius:12px;}
.analysis-section{margin-top:15px;margin-bottom:25px;}
.analysis-section h3{margin-bottom:5px;color:#ffa500;}
.animal-icon{width:80px;height:80px;display:inline-block;margin:0 10px;}
</style>
</head>
<body>

<h1>🐾 动物塑人格测试（终极版）</h1>

<div id="quiz"></div>
<button id="submitBtn">查看结果</button>

<div class="result" id="result">
  <div style="text-align:center;margin-bottom:15px;">
    <img id="mainAnimalIcon" class="animal-icon" alt="主型动物图标">
    <img id="subAnimalIcon" class="animal-icon" alt="副型动物图标">
  </div>
  <h2 id="animalName"></h2>
  <canvas id="radarChart"></canvas>
  <div id="analysis"></div>
</div>

<script>
// -------------------- 题目 --------------------
const questions=[
{q:"1. 当进入一个新环境，你更倾向？", a:[{text:"直接成为焦点",type:"虎"}, {text:"观察后掌控局面",type:"狼"}, {text:"用魅力吸引注意",type:"豹"}, {text:"轻松融入再影响",type:"狐"}, {text:"安静建立稳定感",type:"熊"}]},
{q:"2. 冲突时你的第一反应？", a:[{text:"正面压制",type:"虎"}, {text:"冷静分析",type:"狼"}, {text:"优雅反击",type:"豹"}, {text:"侧面化解",type:"狐"}, {text:"退一步再处理",type:"熊"}]},
{q:"3. 你更害怕？", a:[{text:"被忽视",type:"虎"}, {text:"失控",type:"狼"}, {text:"失去吸引力",type:"豹"}, {text:"被限制",type:"狐"}, {text:"不被需要",type:"熊"}]},
{q:"4. 你理想的状态？", a:[{text:"绝对主导",type:"虎"}, {text:"精准掌控",type:"狼"}, {text:"优雅猎杀",type:"豹"}, {text:"自由灵动",type:"狐"}, {text:"稳固安全",type:"熊"}]},
{q:"5. 你走路的感觉？", a:[{text:"强势",type:"虎"}, {text:"稳重",type:"狼"}, {text:"流畅",type:"豹"}, {text:"轻快",type:"狐"}, {text:"厚重",type:"熊"}]},
{q:"6. 你更适合穿搭？", a:[{text:"硬挺结构",type:"虎"}, {text:"极简轮廓",type:"狼"}, {text:"曲线贴身",type:"豹"}, {text:"飘逸层次",type:"狐"}, {text:"宽松包裹",type:"熊"}]},
{q:"7. 拍照时的姿态？", a:[{text:"直视镜头",type:"虎"}, {text:"微表情控制",type:"狼"}, {text:"侧身曲线",type:"豹"}, {text:"动态抓拍",type:"狐"}, {text:"放松自然",type:"熊"}]},
{q:"8. 你的身体语言？", a:[{text:"侵略性",type:"虎"}, {text:"克制",type:"狼"}, {text:"性感",type:"豹"}, {text:"灵动",type:"狐"}, {text:"沉稳",type:"熊"}]},
{q:"9. 表达愤怒方式？", a:[{text:"直接爆发",type:"虎"}, {text:"冷处理",type:"狼"}, {text:"带刺反击",type:"豹"}, {text:"玩笑化解",type:"狐"}, {text:"内化消化",type:"熊"}]},
{q:"10. 对竞争的态度？", a:[{text:"必赢",type:"虎"}, {text:"策略",type:"狼"}, {text:"游戏",type:"豹"}, {text:"随机",type:"狐"}, {text:"无所谓",type:"熊"}]},
{q:"11. 面对挑战？", a:[{text:"主动出击",type:"虎"}, {text:"精准布局",type:"狼"}, {text:"试探靠近",type:"豹"}, {text:"变化路线",type:"狐"}, {text:"等待时机",type:"熊"}]},
{q:"12. 别人对你的第一印象？", a:[{text:"压迫",type:"虎"}, {text:"冷静",type:"狼"}, {text:"性感",type:"豹"}, {text:"灵动",type:"狐"}, {text:"安全",type:"熊"}]},
{q:"13. 对规则的态度？", a:[{text:"打破",type:"虎"}, {text:"利用",type:"狼"}, {text:"变通",type:"豹"}, {text:"绕开",type:"狐"}, {text:"遵守",type:"熊"}]},
{q:"14. 喜欢的能量？", a:[{text:"强烈",type:"虎"}, {text:"冷峻",type:"狼"}, {text:"性感",type:"豹"}, {text:"轻盈",type:"狐"}, {text:"温厚",type:"熊"}]},
{q:"15. 理想伴侣气场？", a:[{text:"能对抗",type:"虎"}, {text:"能匹配",type:"狼"}, {text:"能欣赏",type:"豹"}, {text:"能陪玩",type:"狐"}, {text:"能依靠",type:"熊"}]},
{q:"16. 你更像？", a:[{text:"战士",type:"虎"}, {text:"指挥官",type:"狼"}, {text:"猎手",type:"豹"}, {text:"游侠",type:"狐"}, {text:"守护者",type:"熊"}]},
{q:"17. 穿搭关键词？", a:[{text:"结构",type:"虎"}, {text:"线条",type:"狼"}, {text:"曲线",type:"豹"}, {text:"层次",type:"狐"}, {text:"体积",type:"熊"}]},
{q:"18. 喜欢的颜色？", a:[{text:"黑红",type:"虎"}, {text:"黑白灰",type:"狼"}, {text:"豹纹/金属",type:"豹"}, {text:"浅色跳色",type:"狐"}, {text:"大地色",type:"熊"}]},
{q:"19. 吸引人的方式？", a:[{text:"威慑",type:"虎"}, {text:"距离感",type:"狼"}, {text:"性感",type:"豹"}, {text:"可爱",type:"狐"}, {text:"安全感",type:"熊"}]},
{q:"20. 人生主题？", a:[{text:"征服",type:"虎"}, {text:"控制",type:"狼"}, {text:"诱导",type:"豹"}, {text:"自由",type:"狐"}, {text:"稳定",type:"熊"}]}
];

// 构建题目
const scores={虎:0,狼:0,豹:0,狐:0,熊:0};
const quiz=document.getElementById("quiz");
questions.forEach((item,i)=>{
  const div=document.createElement("div");
  div.className="question";
  div.innerHTML=`<p>${i+1}. ${item.q}</p>`;
  item.a.forEach(ans=>{
    div.innerHTML+=`<label><input type="radio" name="q${i}" value="${ans.type}"> ${ans.text}</label>`;
  });
  quiz.appendChild(div);
});

// 动物主题
const animalTheme={
  "虎":{color:"#ff6b6b",icon:"https://upload.wikimedia.org/wikipedia/commons/5/56/Tiger_icon.svg"},
  "狼":{color:"#36a2eb",icon:"https://upload.wikimedia.org/wikipedia/commons/0/0e/Wolf_icon.svg"},
  "豹":{color:"#f0c419",icon:"https://upload.wikimedia.org/wikipedia/commons/3/3c/Cheetah_icon.svg"},
  "狐":{color:"#ffa500",icon:"https://upload.wikimedia.org/wikipedia/commons/1/12/Fox_icon.svg"},
  "熊":{color:"#8b5a2b",icon:"https://upload.wikimedia.org/wikipedia/commons/0/08/Bear_icon.svg"}
};

// -------------------- comboAnalysis 25条 --------------------
const comboAnalysis={
"虎-虎":"<div class='analysis-section'><h3>性格分析</h3><p>虎型主导+虎型副型，热情果敢、强势有力，极具领导力与攻击性。</p></div>",
"虎-狼":"<div class='analysis-section'><h3>性格分析</h3><p>虎型主导+狼型副型，勇猛中带策略，冲劲与冷静兼具，擅长把控局势。</p></div>",
"虎-豹":"<div class='analysis-section'><h3>性格分析</h3><p>虎型主导+豹型副型，强烈自信与魅力并存，行动果断、吸引力极强。</p></div>",
"虎-狐":"<div class='analysis-section'><h3>性格分析</h3><p>虎型主导+狐型副型，强势中带灵活，能在掌控与自由之间找到平衡。</p></div>",
"虎-熊":"<div class='analysis-section'><h3>性格分析</h3><p>虎型主导+熊型副型，勇猛而稳重，行动力强同时兼顾安全感。</p></div>",
"狼-虎":"<div class='analysis-section'><h3>性格分析</h3><p>狼型主导+虎型副型，冷静策略中带冲劲，善于掌控和领导。</p></div>",
"狼-狼":"<div class='analysis-section'><h3>性格分析</h3><p>狼型主导+狼型副型，理性冷静、极具计划性和执行力。</p></div>",
"狼-豹":"<div class='analysis-section'><h3>性格分析</h3><p>狼型主导+豹型副型，智慧与魅力并存，策略与吸引力兼具。</p></div>",
"狼-狐":"<div class='analysis-section'><h3>性格分析</h3><p>狼型主导+狐型副型，冷静中灵活，擅长随机应变和自由行动。</p></div>",
"狼-熊":"<div class='analysis-section'><h3>性格分析</h3><p>狼型主导+熊型副型，理性与稳重结合，决策谨慎又有力量感。</p></div>",
"豹-虎":"<div class='analysis-section'><h3>性格分析</h3><p>豹型主导+虎型副型，魅力强大又果敢，行动自信且吸引力极强。</p></div>",
"豹-狼":"<div class='analysis-section'><h3>性格分析</h3><p>豹型主导+狼型副型，性感与智慧并存，优雅而理性。</p></div>",
"豹-豹":"<div class='analysis-section'><h3>性格分析</h3><p>豹型主导+豹型副型，魅力四射、优雅自信、行动敏捷。</p></div>",
"豹-狐":"<div class='analysis-section'><h3>性格分析</h3><p>豹型主导+狐型副型，魅力与灵活并存，优雅又自由。</p></div>",
"豹-熊":"<div class='analysis-section'><h3>性格分析</h3><p>豹型主导+熊型副型，性感中带稳重，吸引力与安全感兼顾。</p></div>",
"狐-虎":"<div class='analysis-section'><h3>性格分析</h3><p>狐型主导+虎型副型，灵动中带力量，机智与冲劲兼具。</p></div>",
"狐-狼":"<div class='analysis-section'><h3>性格分析</h3><p>狐型主导+狼型副型，自由中带策略，随机应变能力强。</p></div>",
"狐-豹":"<div class='analysis-section'><h3>性格分析</h3><p>狐型主导+豹型副型，灵动与魅力结合，行动灵活又吸引眼球。</p></div>",
"狐-狐":"<div class='analysis-section'><h3>性格分析</h3><p>狐型主导+狐型副型，自由灵活、富创造力、善于变化和适应。</p></div>",
"狐-熊":"<div class='analysis-section'><h3>性格分析</h3><p>狐型主导+熊型副型，灵活中带稳重，机智与安全感结合。</p></div>",
"熊-虎":"<div class='analysis-section'><h3>性格分析</h3><p>熊型主导+虎型副型，稳重中带勇猛，安全感与冲劲兼备。</p></div>",
"熊-狼":"<div class='analysis-section'><h3>性格分析</h3><p>熊型主导+狼型副型，稳重理性，既安全又有策略性。</p></div>",
"熊-豹":"<div class='analysis-section'><h3>性格分析</h3><p>熊型主导+豹型副型，稳重中带魅力，安全感与吸引力并存。</p></div>",
"熊-狐":"<div class='analysis-section'><h3>性格分析</h3><p>熊型主导+狐型副型，稳重中带灵活，安全感与机智结合。</p></div>",
"熊-熊":"<div class='analysis-section'><h3>性格分析</h3><p>熊型主导+熊型副型，稳重安全、踏实可靠，性格沉稳。</p></div>"
};

// -------------------- 雷达图变量 --------------------
let radarChart=null;

// -------------------- 计算结果 --------------------
function calculate(){
  for(let key in scores){scores[key]=0;}
  for(let i=0;i<questions.length;i++){
    const selected=document.querySelector(`input[name="q${i}"]:checked`);
    if(selected){scores[selected.value]++;}
  }
  const sortedTypes=Object.entries(scores).sort((a,b)=>b[1]-a[1]);
  const mainType=sortedTypes[0][0];
  const subType=sortedTypes[1][0];

  document.getElementById("result").style.display="block";
  document.getElementById("animalName").innerText=`你的动物塑类型：${mainType}（主型） + ${subType}（副型）`;
  document.getElementById("result").style.background=`linear-gradient(120deg, ${animalTheme[mainType].color}33, ${animalTheme[subType].color}33)`;
  document.getElementById("mainAnimalIcon").src=animalTheme[mainType].icon;
  document.getElementById("subAnimalIcon").src=animalTheme[subType].icon;

  renderChart(mainType,subType);

  const key=`${mainType}-${subType}`;
  document.getElementById("analysis").innerHTML = comboAnalysis[key] || "<p>暂无分析内容</p>";
}

// -------------------- 雷达图绘制 --------------------
function renderChart(main,sub){
  const ctx=document.getElementById("radarChart");
  if(radarChart){radarChart.destroy();}
  radarChart=new Chart(ctx,{
    type:'radar',
    data:{
      labels:["力量感","冷感度","攻击性","柔韧度","野性度"],
      datasets:[
        {label:main,data:getData(main),backgroundColor:animalTheme[main].color+"33",borderColor:animalTheme[main].color,borderWidth:2},
        {label:sub,data:getData(sub
