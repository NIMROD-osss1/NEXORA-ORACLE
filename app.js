const entries = [
 {type:"boss",tag:"شخصية · زعيم",name:"مارغيت، نذير السقوط",en:"Margit, the Fell Omen",desc:"مواجهة مبكرة تختبر قدرة اللاعب على قراءة الهجمات وإدارة توقيت المراوغة."},
 {type:"boss",tag:"شخصية · زعيم",name:"غودريك المطعّم",en:"Godrick the Grafted",desc:"أحد حكام الأراضي الوسطى، ويرتبط بقلعة ستورمفيل ورموز القوة الموروثة."},
 {type:"boss",tag:"شخصية · زعيم",name:"رادان، رعب النجوم",en:"Starscourge Radahn",desc:"محارب أسطوري ارتبط اسمه بالنجوم وبحدث مهرجان رادان."},
 {type:"place",tag:"منطقة",name:"ليمغريف",en:"Limgrave",desc:"منطقة البداية الواسعة، وتضم مواقع استكشاف متعددة وطرقاً تؤدي إلى مناطق أخرى."},
 {type:"place",tag:"منطقة",name:"قلعة ستورمفيل",en:"Stormveil Castle",desc:"قلعة محصنة في ليمغريف، وتُعد من أبرز المسارات الرئيسية المبكرة."},
 {type:"lore",tag:"مفهوم",name:"الرون العظيم",en:"Great Rune",desc:"قوة مرتبطة بشظايا الخاتم، ويمكن تفعيلها وفق آليات اللعبة."},
 {type:"lore",tag:"مفهوم",name:"النعمة",en:"Sites of Grace",desc:"نقاط استراحة وإرشاد تساعد اللاعب على الاستعداد ومتابعة رحلته."}
];
const results=document.querySelector("#results"),search=document.querySelector("#search"),count=document.querySelector("#count");
let filter="all";
function render(){const q=search.value.trim().toLowerCase();const list=entries.filter(x=>(filter==="all"||x.type===filter)&&(!q||(x.name+" "+x.en+" "+x.desc).toLowerCase().includes(q)));
count.textContent=`${list.length} نتيجة`;results.innerHTML=list.length?list.map(x=>`<article class="card"><span class="tag">${x.tag}</span><h3>${x.name}</h3><p>${x.desc}</p><p style="margin-top:12px;color:#8c829f;font-size:11px;direction:ltr;text-align:right">${x.en}</p></article>`).join(""):'<div class="empty">لا توجد نتائج مطابقة. جرّب كلمة أخرى.</div>';}
document.querySelectorAll("[data-filter]").forEach(b=>b.addEventListener("click",()=>{filter=b.dataset.filter;document.querySelectorAll("[data-filter]").forEach(x=>x.classList.toggle("active",x===b));render()}));
search.addEventListener("input",render);document.querySelector("#clear").addEventListener("click",()=>{search.value="";render()});render();
