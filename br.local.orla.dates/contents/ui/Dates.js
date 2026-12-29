function date(y,m,d) { return new Date(y,m,d,12) }
function serial(d) { return Date.UTC(d.getFullYear(),d.getMonth(),d.getDate())/86400000 }
function offset(y,m) { return (date(y,m,1).getDay()+6)%7 }
function shift(d,delta) {
    const y=d.getFullYear(), m=d.getMonth()+delta
    return date(y,m,Math.min(d.getDate(),date(y,m+1,0).getDate()))
}
function week(d) {
    const thursday=date(d.getFullYear(),d.getMonth(),d.getDate()+3-(d.getDay()+6)%7)
    return Math.floor((serial(thursday)-serial(date(thursday.getFullYear(),0,1)))/7)+1
}
function easter(year) {
    const a=year%19,b=Math.floor(year/100),c=year%100
    const h=(19*a+b-Math.floor(b/4)-Math.floor((b-Math.floor((b+8)/25)+1)/3)+15)%30
    const l=(32+2*(b%4)+2*Math.floor(c/4)-h-c%4)%7
    const n=h+l-7*Math.floor((a+11*h+22*l)/451)+114
    return date(year,Math.floor(n/31)-1,n%31+1)
}
function events(y) {
    const e=easter(y)
    const days=[
        [1,1,"Confraternização Universal"],[4,21,"Tiradentes"],[5,1,"Dia do Trabalho"],
        [9,7,"Independência do Brasil"],[10,12,"Nossa Senhora Aparecida"],[11,2,"Finados"],
        [11,15,"Proclamação da República"],[11,20,"Consciência Negra"],[12,25,"Natal"],
        [12,24,"Véspera de Natal",true],[12,31,"Véspera de Ano Novo",true],
        [6,12,"Dia dos Namorados",true]
    ]
    for(const [delta,name] of [[-47,"Carnaval"],[-2,"Paixão de Cristo"],[0,"Páscoa"],[60,"Corpus Christi"]])
        days.push([e.getMonth()+1,e.getDate()+delta,name,delta!==-2])
    return days.map(([m,d,name,extra])=>{
        const when=date(y,m-1,d)
        return {when:when,name:name,extra:!!extra,serial:serial(when)}
    }).sort((a,b)=>a.serial-b.serial)
}
function cap(s) { return s.charAt(0).toUpperCase()+s.slice(1) }
function shortDate(d) { return d.getDate()+" "+["jan","fev","mar","abr","mai","jun","jul","ago","set","out","nov","dez"][d.getMonth()] }
