function date(y,m,d) { return new Date(y,m,d,12) }
function serial(d) { return Date.UTC(d.getFullYear(),d.getMonth(),d.getDate())/86400000 }
function offset(y,m,firstDay=1) { return (date(y,m,1).getDay()+7-firstDay)%7 }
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
        [1,1,"New Year’s Day"],[4,21,"Tiradentes"],[5,1,"Labour Day"],
        [9,7,"Brazilian Independence Day"],[10,12,"Our Lady of Aparecida"],[11,2,"All Souls’ Day"],
        [11,15,"Proclamation of the Republic"],[11,20,"Black Awareness Day"],[12,25,"Christmas"],
        [12,24,"Christmas Eve",true],[12,31,"New Year’s Eve",true],
        [6,12,"Brazilian Valentine’s Day",true]
    ]
    for(const [delta,name] of [[-47,"Carnival"],[-2,"Good Friday"],[0,"Easter"],[60,"Corpus Christi"]])
        days.push([e.getMonth()+1,e.getDate()+delta,name,delta!==-2])
    return days.map(([m,d,name,extra])=>{
        const when=date(y,m-1,d)
        return {when:when,name:name,extra:!!extra,serial:serial(when)}
    }).sort((a,b)=>a.serial-b.serial)
}
function cap(s) { return s.charAt(0).toUpperCase()+s.slice(1) }
function shortDate(d, locale, format) {
    const month = locale.standaloneMonthName(d.getMonth(), format).replace(/\.$/, "")
    const day = d.getDate()
    if (/^(zh|ja)_/.test(locale.name)) return (d.getMonth() + 1) + "月" + day + "日"
    if (/^ko_/.test(locale.name)) return (d.getMonth() + 1) + "월 " + day + "일"
    return locale.dateFormat(format).indexOf("M") < locale.dateFormat(format).indexOf("d")
        ? month + " " + day : day + " " + month
}
