%% Count Block Length - Helper Function

function blockLength = countBlockLength(tags, startIdx, tagChar)

runLen = 0;
j = startIdx;

while j <= length(tags) && tags(j) == tagChar
    runLen = runLen + 1;
    j = j + 1;
end

blockLength = runLen;