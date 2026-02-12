%% Count Zeros - Helper Function

function numZeros = countZeros(s, startIdx)

numZeros = 0; 
currentIdx = startIdx; 

while currentIdx <= length(s) && s(currentIdx) == 0
    numZeros = numZeros+1; 
    currentIdx = currentIdx+1;
end
