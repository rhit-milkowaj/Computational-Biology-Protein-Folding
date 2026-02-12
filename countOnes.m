function count = countOnes(group)

count = 0;

for i=1:length(group)
    ar = group{i};
    for num = ar
        if num==1
            count = count+1;
        end
    end
end
