'use strict'
const $ = id => document.getElementById(id)
const money = amount => Number(amount).toLocaleString('ru-RU', {style:'currency',currency:'RUB'})
const displayDate = iso => iso.split('-').reverse().join('.')
const now = new Date()
const today = [now.getFullYear(), now.getMonth()+1, now.getDate()].map(x=>String(x).padStart(2,'0')).join('-')
let timeout

function notify(message, error=false) {
  const box = $('notice')
  ;(document.querySelector('dialog[open]') || document.body).append(box)
  box.className = error ? 'error' : ''
  box.textContent = message
  box.hidden = false
  clearTimeout(timeout)
  timeout = setTimeout(()=>box.hidden=true, 5500)
}

// Для CSV браузер сам указывает границу частей multipart/form-data.
async function api(url, method='GET', data) {
  const options = {method}
  if (data instanceof FormData) options.body = data
  else if (data) {
    options.headers = {'Content-Type':'application/json'}
    options.body = JSON.stringify(data)
  }
  let response
  try { response = await fetch(url, options) }
  catch { throw Error('Нет связи с сервером. Проверьте подключение.') }
  const result = await response.json().catch(()=>null)
  if (response.ok) return result
  if (response.status === 401 && url !== '/login') location.replace('/login')
  if (response.status === 409) throw Error('Этот логин уже занят.')
  if (response.status === 422 && url === '/receipts/upload' && result?.message === 'некорректное количество товара')
    throw Error('Проверьте заголовки, цены, количество и номера категорий в CSV.')
  throw Error(result?.message || (response.status === 422 ? 'Проверьте заполнение полей.' : 'Сервер не смог обработать запрос.'))
}

function on(element, event, task) {
  element?.addEventListener(event, async e=>{
    e.preventDefault()
    const control = e.submitter || element
    if (control.disabled) return
    control.disabled = true
    $('notice').hidden = true
    try { await task(e) }
    catch (error) { notify(error.message, true) }
    finally { control.disabled = false }
  })
}
function values(form) {
  return Object.fromEntries(new FormData(form))
}
document.addEventListener('input', e=>e.target.setCustomValidity?.(''))
document.addEventListener('submit', e=>{
  for (const input of e.target.querySelectorAll('input[required]')) {
    if (!input.value.trim()) {
      e.preventDefault()
      e.stopPropagation()
      input.setCustomValidity('Заполните поле.')
      input.reportValidity()
      return
    }
  }
}, true)

on($('register'),'submit',async()=>{
  await api('/register','POST',values($('register')))
  location.assign('/login?registered=1')
})
if ($('register')) $('register').elements.birth.max = today
if ($('login') && new URLSearchParams(location.search).has('registered')) notify('Аккаунт создан. Войдите с новым паролем.')
on($('login'),'submit',async()=>{
  await api('/login','POST',values($('login')))
  location.replace('/')
})
on($('logout'),'click',async()=>{
  await api('/logout','POST')
  location.replace('/login')
})
window.addEventListener('pageshow', event=>{
  if (event.persisted && $('history')) location.reload()
})

function node(parent, tag, text, className='') {
  const el = document.createElement(tag)
  el.textContent = text
  el.className = className
  parent.append(el)
  return el
}

let receipts = [], categories = [], current, editId
// receipt_total возвращает поля Receipt и последним столбцом сумму.
function parseReceipt(row) {
  return {id:row[0], date:row[1], count:row[3], total:row.at(-1)}
}
function populate(rows, period='') {
  receipts = rows
  const months = new Set(receipts.map(r=>r.date.slice(0,7)))
  $('period').replaceChildren(new Option('За всё время',''))
  for (const month of months) {
    const title = new Date(month+'-01T12:00:00').toLocaleDateString('ru-RU',{month:'long',year:'numeric'})
    $('period').add(new Option(title,month))
  }
  $('period').value = months.has(period) ? period : ''
  render()
}
function render() {
  const rows = receipts.filter(r=>r.date.startsWith($('period').value))
  const total = rows.reduce((sum,r)=>sum+Math.round(r.total*100),0)/100
  $('sum').textContent = money(total)
  $('count').textContent = rows.length
  $('average').textContent = rows.length ? money(total/rows.length) : '—'
  $('history').replaceChildren()
  $('empty').hidden = rows.length > 0
  for (const receipt of rows) {
    const tr = node($('history'),'tr','')
    const button = node(node(tr,'td',''),'button','№ '+receipt.id,'link')
    button.setAttribute('aria-label','Открыть чек № '+receipt.id)
    node(tr,'td',displayDate(receipt.date))
    node(tr,'td',receipt.count)
    node(tr,'td',money(receipt.total))
    node(tr,'td','›')
    on(tr,'click',()=>showReceipt(receipt.id))
  }
}
if ($('initial')) {
  populate(JSON.parse($('initial').textContent))
  $('period').addEventListener('change',render)
}
for (const dialog of document.querySelectorAll('dialog')) {
  dialog.addEventListener('close',()=>{ if (dialog.contains($('notice'))) $('notice').hidden=true })
}
for (const button of document.querySelectorAll('[data-close]')) {
  button.onclick = ()=>button.closest('dialog').close()
}
async function loadCategories() {
  categories = await api('/categories')
  if (!categories.length) throw Error($('category') ? 'Сначала добавьте категорию.' : 'Нет активных категорий. Обратитесь к администратору.')
}
async function showReceipt(id) {
  const [data, list] = await Promise.all([api('/receipts/'+id),api('/categories')])
  categories = list
  current = parseReceipt(data.receipt)
  current.items = data.items.map(row=>({name:row[2],price:row[4],count:row[5],category:row[6]}))
  $('number').textContent = 'Чек № '+id
  $('day').textContent = displayDate(current.date)
  $('products').replaceChildren()
  for (const item of current.items) {
    const row = node($('products'),'div','','bar product')
    const desc = node(row,'div',item.name)
    const category = categories.find(c=>c[0]===item.category)
    node(desc,'small',(category?.[1] || 'Категория № '+item.category)+' · '+item.count+' × '+money(item.price))
    node(row,'b',money(item.price*item.count))
  }
  $('amount').textContent = money(current.total)
  $('details').showModal()
}
function updateTotal() {
  let sum = 0
  for (const row of $('items').children) {
    const [,price,count] = row.querySelectorAll('input')
    sum += Math.round(Number(price.value)*100)*Number(count.value)
  }
  $('total').textContent = money(sum/100)
}
function addLine(item) {
  const row = $('line').content.firstElementChild.cloneNode(true)
  const [name,price,count,select] = row.querySelectorAll('input,select')
  for (const [id,label] of categories) select.add(new Option(label,id))
  if (item) {
    name.value = item.name
    price.value = item.price
    count.value = item.count
    if (!categories.some(c=>c[0]===item.category)) select.add(new Option('Категория № '+item.category,item.category))
    select.value = item.category
  }
  row.querySelector('button').onclick = ()=>{
    if ($('items').childElementCount > 1) row.remove()
    updateTotal()
  }
  $('items').append(row)
  updateTotal()
  return name
}
function edit(receipt) {
  editId = receipt?.id
  $('editorTitle').textContent = editId ? 'Изменить чек № '+editId : 'Новый чек'
  $('date').value = receipt?.date || today
  $('items').replaceChildren()
  if (receipt) receipt.items.forEach(addLine)
  else addLine()
  $('editor').showModal()
}
on($('new'),'click',async()=>{ await loadCategories(); edit() })
on($('edit'),'click',()=>{ $('details').close(); edit(current) })
on($('add'),'click',()=>addLine().focus())
$('items')?.addEventListener('input',updateTotal)
async function refresh(message, period) {
  try { populate((await api('/receipts')).map(parseReceipt),period) }
  catch { notify(message+'. Обновите страницу для получения списка.',true); return }
  notify(message)
}
on($('purchase'),'submit',async()=>{
  const items = Array.from($('items').children,row=>{
    const [name,price,count,category] = row.querySelectorAll('input,select')
    return {product_name:name.value.trim(),product_price:price.value,product_count:Number(count.value),product_category_id:Number(category.value)}
  })
  const date = $('date').value
  await api(editId ? '/receipts/'+editId : '/receipts',editId ? 'PUT' : 'POST',{date,items})
  $('editor').close()
  await refresh('Чек сохранён',$('period').value ? date.slice(0,7) : '')
})
on($('remove'),'click',()=>{
  $('details').close()
  $('question').textContent = 'Чек № '+current.id+' на '+money(current.total)+' исчезнет из истории покупок.'
  $('confirm').showModal()
})
on($('delete'),'click',async()=>{
  await api('/receipts/'+current.id,'DELETE')
  $('confirm').close()
  await refresh('Чек удалён',$('period').value)
})
on($('category'),'click',()=>$('categoryDialog').showModal())
on($('categoryForm'),'submit',async()=>{
  await api('/categories','POST',values($('categoryForm')))
  $('categoryForm').reset()
  $('categoryDialog').close()
  notify('Категория добавлена')
})
on($('import'),'click',async()=>{
  await loadCategories()
  $('codes').replaceChildren()
  for (const [id,label] of categories) node($('codes'),'p',id+' · '+label)
  const example = 'product_name,product_price,product_count,product_category_id\nМолоко,80,2,'+categories[0][0]+'\n'
  $('example').href = 'data:text/csv;charset=utf-8,'+encodeURIComponent(example)
  $('importer').showModal()
})
on($('csv'),'submit',async()=>{
  await api('/receipts/upload','POST',new FormData($('csv')))
  $('csv').reset()
  $('importer').close()
  await refresh('Чек загружен','')
})
