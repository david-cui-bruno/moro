import {test} from 'node:test';import assert from 'node:assert/strict';import {organize,validateInput} from './index.mjs';
const source={text:'3 eggs\n番茄适量'};const recipe={title:'番茄炒蛋',author:'',ingredients:['3 eggs','番茄适量'],equipment:[],steps:['打散鸡蛋'],sourceLanguage:'Chinese and English',warnings:['Cooking time not specified'],translation:''};
const deps={authorize:async()=>true,claim:async()=>true,generate:async()=>recipe};
test('requires authentication',async()=>assert.equal((await organize(source,deps,null)).status,401));
test('rejects invalid token',async()=>assert.equal((await organize(source,{...deps,authorize:async()=>false},'bad')).status,401));
test('limits imports before model invocation',async()=>{let called=false;const r=await organize(source,{...deps,claim:async()=>false,generate:async()=>{called=true}},'ok');assert.equal(r.status,429);assert.equal(called,false)});
test('rejects oversized or unsupported images',()=>assert.throws(()=>validateInput({text:'',images:[{mime:'text/html',data:'x'}]})));
test('keeps source language and uncertain quantities',async()=>{const r=await organize(source,deps,'ok');assert.equal(r.status,200);assert.equal(r.body.ingredients[1],'番茄适量');assert.equal(r.body.author,'');assert.equal(r.body.warnings.length,1)});
test('rejects incomplete model output',async()=>assert.equal((await organize(source,{...deps,generate:async()=>({title:'bad'})},'ok')).status,502));
