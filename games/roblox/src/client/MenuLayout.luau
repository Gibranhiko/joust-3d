-- Logical pixels. Reserve the scene beside the menu, or above it in portrait.
return function(width,height,page,count)
    local upright=height>width
    local scale=math.min(1.3,math.max(1,math.min(width/880,height/520)),math.max(1,width-20)/360)
    local available=(height-12)/scale
    local info=page=="home" or page=="nest"
    local help=page=="help"
    local small=available<305
    local detail=if not info then 0 elseif small then 22 else 46
    local minimum=if help then 36 else 46
    local foot=available>=84+minimum*count+detail
    local extra=detail+(if foot then 26 else 0)
    local step=math.clamp((available-extra-66)/count,minimum,if help then 44 else 54)
    local top=math.min(146,available-extra-step*count)
    local minTop=if small then 32 else 48
    if top<minTop then
        top=minTop
        step=math.max(1,(available-extra-top)/count)
    end
    local total=top+step*count+extra
    local x=if upright then (width-360*scale)/2 else math.min(width*.055,math.max(0,(width-360*scale)/2))
    local y=if upright then math.max(4,height-total*scale-16) else (height-total*scale)/2
    return {scale=scale,x=x,y=y,upright=upright,top=top,step=step,total=total,footer=foot,detail=detail}
end
