// Original Saffron artwork. Run from rider/ with @resvg/resvg-js installed.
const {Resvg}=require('@resvg/resvg-js'), fs=require('fs')
const ink='#242032',cream='#fff5d8',gold='#ffbe35',red='#fa4933',teal='#13786f'
const repeat=(n,f)=>Array.from({length:n},(_,i)=>f(i)).join('')
const rect=(x,y,w,h,c,r=0)=>`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" fill="${c}"/>`
const dot=(x,y,r,c)=>`<circle cx="${x}" cy="${y}" r="${r}" fill="${c}"/>`
const path=(d,c,s='none',w=1)=>`<path d="${d}" fill="${c}" stroke="${s}" stroke-width="${w}" stroke-linejoin="round" stroke-linecap="round"/>`
const g=(x,y,s)=>`<g transform="translate(${x} ${y})">${s}</g>`
const label=(x,y,t,c,size)=>`<text x="${x}" y="${y}" font-family="Arial" font-weight="bold" text-anchor="middle" font-size="${size}" fill="${c}">${t}</text>`
function save(name,w,h,s){
 const svg=`<svg xmlns="http://www.w3.org/2000/svg" width="${w*3}" height="${h*3}" viewBox="0 0 ${w} ${h}">${s}</svg>`
 fs.writeFileSync('art/'+name+'.png',new Resvg(svg).render().asPng())
}
save('sky',390,420,`<defs><linearGradient id="sun" x2="0" y2="1"><stop stop-color="#ffbd76"/><stop offset=".62" stop-color="#fff2c4"/></linearGradient></defs>`+rect(0,0,390,420,'url(#sun)')+dot(299,145,51,'#fff6bc')+
 path('M57 126q7 -6 14 2q4 -10 14 -9M91 108q5 -4 10 1q3 -6 9 -5','none','#9d5550',2))
save('town',780,420,repeat(15,i=>g(i*52,145+(i*37)%63,rect(0,0,53,160,'#f6a076')+rect(8,-10,19,11,'#f6a076')+rect(38,-26,2,26,'#f6a076')+repeat(8,k=>rect(6+k%3*15,9+Math.floor(k/3)*17,7,10,'#ffcc91')))))
const shop=(name,c,b,h)=>g(0,h,rect(0,0,165,332-h,b)+rect(0,-6,165,8,c)+
 repeat(4,i=>g(11+i*38,9,rect(0,0,27,38,cream,4)+rect(3,4,21,31,'#9d615c',2)+rect(11,4,3,31,b)+rect(3,18,21,3,b)))+
 rect(8,54,149,29,c,3)+label(82,74,name,cream,17)+
 rect(9,89,145,332-h-94,cream)+rect(15,98,87,332-h-110,'#704656')+rect(109,98,39,332-h-103,'#704656')+
 repeat(11,i=>g(i*15,85,path('M0 0h15v13q-7 11 -15 0Z',i%2?cream:c)))+rect(22,113,3,13,cream)+rect(29,113,3,13,cream))
const tree=g(0,0,rect(-4,247,8,85,'#753f42')+dot(-9,256,20,'#216c63')+dot(6,236,24,'#459069')+dot(12,257,17,'#307e62')+dot(0,227,12,'#86aa5b')+rect(-16,311,32,21,'#d76043',4))
save('street',780,420,rect(0,299,780,40,'#f5b986')+g(0,0,shop('P A S T A','#c64b39','#f28761',178))+g(165,0,shop('CAFFÈ',teal,'#ffcd7b',155))+g(409,0,shop('GELATO','#be495d','#ffa589',186))+g(574,0,shop('FORNO','#92513d','#e69062',171))+g(335,0,tree)+g(579,0,tree)+g(749,0,tree)+rect(0,331,780,9,cream)+rect(0,340,780,80,'#835468')+rect(0,344,780,3,'#eea27b')+repeat(6,i=>rect(i*130,393,67,5,'#ffddaa',2)))
save('wheel',60,60,dot(30,30,30,ink)+dot(30,30,22,'#55475c')+dot(30,30,18,cream)+dot(30,30,15,ink)+repeat(5,i=>`<g transform="rotate(${72*i} 30 30)">${rect(28,13,4,18,cream,2)}</g>`)+dot(30,30,8,cream)+dot(30,30,4,'#876379')+path('M11 13Q19 4 32 5','none','#655669',2))
save('shadow',270,20,'<ellipse cx="135" cy="10" rx="135" ry="10" fill="#422037" opacity=".54"/>')
// Wheel centres in the scene are (123,347) and (266,347).
const shape=(d,c)=>path(d,c,ink,3)
const line=(d,c,w)=>path(d,'none',c,w)
save('rider',390,420,
 line('M245 269L266 347',ink,11)+line('M246 273L266 347','#aaa2ae',5)+
 shape('M236 335Q243 304 275 312Q293 314 302 333Q269 314 236 335Z',gold)+
 shape('M91 281L169 281Q200 293 184 331H217Q244 305 225 265L247 260Q274 300 226 346H162L149 321H87Z',red)+
 shape('M89 330Q77 292 119 290H166Q182 296 180 331Z',gold)+line('M97 313Q98 301 115 298H145','#fff5bf',4)+
 rect(80,302,10,16,red,3)+rect(93,275,90,17,ink,8)+line('M123 347L158 344',ink,17)+line('M123 347L158 344','#655569',9)+
 shape('M220 268L217 250Q230 236 249 245L256 267Z',red)+shape('M246 246Q268 240 259 262H247Z',cream)+
 line('M231 251L237 221',ink,4)+dot(237,220,9,ink)+dot(239,217,4,'#f9d2ac')+
 shape('M133 260L178 253L219 275Q227 279 222 291L211 321L190 319L193 295L150 287Q126 286 133 260Z','#35304a')+
 line('M158 271L207 285L201 309','#585475',5)+shape('M190 313L212 317Q216 322 226 323L226 331H185Z',cream)+
 shape('M147 216Q151 195 185 194Q204 193 210 220L190 267L131 263Z',teal)+
 path('M136 256L181 260L173 237L150 235Z','#095b5a')+line('M149 244L158 218Q163 205 179 205','#42b895',5)+
 shape('M168 185L173 200L188 203L199 181Z','#b05a39')+
 shape('M164 145Q205 126 211 166L216 175L211 178Q213 196 195 195L176 188Z','#ef9a60')+
 dot(205,166,2.7,ink)+line('M199 159L206 158',ink,3)+line('M203 185Q207 187 211 183',ink,2)+
 shape('M156 183Q136 149 161 128Q192 103 214 143L223 148Q207 155 186 154L181 182Z',gold)+
 path('M150 159Q148 131 179 122Q162 133 165 158Z',red)+line('M160 140Q174 121 193 131',cream,4)+
 dot(172,169,12,ink)+dot(172,169,7,'#584960')+line('M177 178L193 194',ink,4)+
 shape('M161 192Q172 203 192 197L190 209Q175 216 155 200Z',red)+
 line('M187 220L201 246L232 252',ink,23)+line('M187 220L201 246L232 252','#149988',17)+
 line('M187 216L201 240','#66c8a1',4)+line('M216 244L213 256',cream,5)+dot(232,252,10,ink)+
 shape('M73 215L138 212L141 275H74Z',ink)+rect(81,223,52,44,'#45394f',6)+
 line('M83 218H132',gold,4)+dot(107,244,15,gold)+label(107,251,'S',ink,20)+
 line('M240 280Q247 301 232 317','#ff976b',4))
save('scarf',76,28,path('M76 13Q54 -6 33 9Q18 18 0 6L9 18L2 25Q24 30 41 18Q54 11 76 22Z',red,ink,2))
