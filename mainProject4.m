%% BMTH413 Project 4 - Main Plot
str_data = [];
chars = 'PH';
n=111;

for j=1:1111
    string = chars(randi(length(chars), 1, n));
    
    for i=1:6

        blockingOption = i;
        [b,z,x,y,BPrime,B2Prime,blockTagPrime,blockTag2Prime] = buildBlocks(string, blockingOption);

        xStart = 0;

        if BPrime(1) == 1   % If black circle, start on face
            yStart = 0;
        else   % If white circle, start above face
            yStart = 1;
        end

        [~,~,numPairs(i)] = plot_Seq(BPrime, B2Prime, blockTagPrime, blockTag2Prime, xStart, yStart);

    end
    str_data = [str_data;numPairs];
end
figure()
boxplot(str_data)

