const $ = id => document.getElementById(id)
const money = x => Number(x).toLocaleString('ru-RU',{style:'currency',currency:'RUB'})
const today = $('date')?.value
let timer, editId, revision=0

function notify(text,error=false){
  const n=$('notice')
  ;(document.querySelector('dialog[open]') || document.body).append(n)
  n.textContent=text
  n.className=error?'error':''
  n.hidden=false
  clearTimeout(timer)
  timer=setTimeout(()=>n.hidden=true,4000)
}
async function api(url, method='GET', data){
  const file=data instanceof FormData
  const r=await fetch(url,{method,headers:file?{}:{'Content-Type':'application/json'},
    body:file?data:JSON.stringify(data)})
  const result=await r.json()
  if(!r.ok){
    if(r.status===401 && !$('auth')) location.assign('/login')
    throw Error(result.message || 'Проверьте заполнение полей')
  }
  return result
}
function action(el,event,fn){
  el?.addEventListener(event,async e=>{
    e.preventDefault()
    const btn=e.submitter||el
    btn.disabled=true
    try{await fn()}catch(err){notify(err.message,true)}finally{btn.disabled=false}
  })
}
const fields=id=>Object.fromEntries(new FormData($(id)))
action($('auth'),'submit',async()=>{
  await api(location.pathname,'POST',fields('auth'))
  location.assign(location.pathname==='/register'?'/login':'/')
})
action($('logout'),'click',async()=>{await api('/logout','POST');location.assign('/login')})
document.querySelectorAll('[data-close]').forEach(b=>b.onclick=()=>b.closest('dialog').close())
function node(parent,tag,text,cls=''){
  const el=document.createElement(tag)
  el.textContent=text
  el.className=cls
  parent.append(el)
  return el
}
async function refresh(){
  const m=$('month').value
  if(!m)return
  const key=++revision
  const [all,categories]=await Promise.all([api('/receipts'),api('/summary?month='+m+'-01')])
  if(key!==revision)return
  const rows=all.filter(r=>r.date.startsWith(m))
  const total=rows.reduce((s,r)=>s+Number(r.total_price),0)
  $('sum').textContent=money(total)
  $('count').textContent='Чеков за месяц · '+rows.length
  $('empty').hidden=rows.length>0
  $('history').replaceChildren()
  const days=Array(new Date(...[...m.split('-').map(Number),0]).getDate()).fill(0)
  for(const r of rows){
    days[Number(r.date.slice(-2))-1]+=Number(r.total_price)
    const tr=node($('history'),'tr','')
    for(const v of [r.date.split('-').reverse().join('.'),'№ '+r.receipt_id+(r.file_id?' · CSV':''),r.amount_position,money(r.total_price)])node(tr,'td',v)
    const td=node(tr,'td','')
    action(node(td,'button','Открыть','light'),'click',async()=>openEditor(await api('/receipts/'+r.receipt_id)))
    action(node(td,'button','Удалить','danger'),'click',async()=>{
      if(!confirm('Удалить чек № '+r.receipt_id+'?'))return
      await api('/receipts/'+r.receipt_id,'DELETE')
      await refresh()
      notify('Чек удалён')
    })
  }
  $('last').textContent=days.length
  $('bars').replaceChildren()
  days.forEach((v,i)=>{
    const bar=document.createElementNS('http://www.w3.org/2000/svg','rect')
    const h=Math.max(2,90*v/Math.max(1,...days))
    for(const [k,val] of Object.entries({x:i*360/days.length,y:94-h,width:8,height:h,rx:2}))bar.setAttribute(k,val)
    const title=document.createElementNS(bar.namespaceURI,'title')
    title.textContent=(i+1)+' · '+money(v)
    bar.append(title)
    $('bars').append(bar)
  })
  $('breakdown').replaceChildren()
  if(!categories.length)node($('breakdown'),'p','Здесь появятся расходы по категориям.')
  for(const c of categories){
    const row=node($('breakdown'),'div','','bar')
    node(row,'span',c.name)
    node(row,'b',money(c.total))
    const p=node($('breakdown'),'progress','')
    p.max=total||1
    p.value=c.total
  }
}
function line(item){
  const row=$('line').content.firstElementChild.cloneNode(true)
  if(item)row.querySelectorAll('input,select').forEach((el,i)=>el.value=item[['product_name','product_price','product_count','product_category_id'][i]])
  row.querySelector('button').onclick=()=>{if($('items').childElementCount>1)row.remove()}
  $('items').append(row)
}
function openEditor(r){
  editId=r?.receipt_id
  $('purchase').querySelector('h2').textContent=editId?'Чек № '+editId:'Новый чек'
  $('date').value=r?.date||today
  $('items').replaceChildren()
  ;(r?.items||[null]).forEach(line)
  $('editor').showModal()
}
async function saved(dialog,day){
  $(dialog).close()
  $('month').value=day.slice(0,7)
  await refresh()
  notify('Чек сохранён')
}
action($('new'),'click',()=>openEditor())
action($('plus'),'click',()=>line())
action($('purchase'),'submit',async()=>{
  const items=Array.from($('items').children,row=>{
    const [product_name,product_price,product_count,product_category_id]=Array.from(row.querySelectorAll('input,select'),el=>el.value)
    return {product_name,product_price,product_count,product_category_id}
  })
  const date=$('date').value
  await api(editId?'/receipts/'+editId:'/receipts',editId?'PUT':'POST',{items,date})
  await saved('editor',date)
})
action($('upload'),'click',()=>$('importer').showModal())
action($('csv'),'submit',async()=>{
  await api('/receipts/upload','POST',new FormData($('csv')))
  $('csv').reset()
  await saved('importer',today)
})
action($('addCategory'),'click',()=>$('category').showModal())
action($('categoryForm'),'submit',async()=>{
  await api('/categories','POST',fields('categoryForm'))
  location.reload()
})
if($('month')){
  action($('month'),'change',refresh)
  refresh().catch(e=>notify(e.message,true))
}
