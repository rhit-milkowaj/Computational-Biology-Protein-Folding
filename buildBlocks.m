function [b, z, x, y, BPrime, B2Prime, blockTagPrime, blockTag2Prime] = buildBlocks(string, option)

n = length(string);


% Convert P/H (P=0, H=1)
s = zeros(1, n);
for seqIdx = 1:n
    if string(seqIdx) == 'H'
        s(seqIdx) = 1;
    end
end

% Initialize b,z
b = {};
z = {};

% Build z0 (any length of zeros)
seqIdx = 1;   % Index in sequence
z{1} = [];
while seqIdx <= n && s(seqIdx) == 0
    z{1}(end+1) = 0;
    seqIdx = seqIdx + 1;
end

% Initializations
blockIdx = 0;   % Index within certain block
zIdx = 1;

while seqIdx <= n

    % Initialize each new block
    blockIdx = blockIdx + 1;
    b{blockIdx} = 1;
    seqIdx = seqIdx + 1;

    % Build next b
    while seqIdx <= n
        numZeros = countZeros(s, seqIdx);   % Count number of zeros

        if (seqIdx+numZeros) > n
            break
        end

        if mod(numZeros,2) == 1   % If odd number of zeros
            b{blockIdx} = [b{blockIdx} zeros(1,numZeros) 1];
            seqIdx = seqIdx + numZeros + 1;
        else
            break
        end
    end

    % Build next z
    zIdx = zIdx + 1;
    z{zIdx} = [];

    while seqIdx <= n && s(seqIdx) == 0
        z{zIdx}(end+1) = 0;
        seqIdx = seqIdx + 1;
    end

end

m = length(b);

% Build x and y
x = {};
y = {};
xIdx = 0;
yIdx = 0;

for seqIdx = 1:length(b)
    if mod(seqIdx,2) == 1   % Odd index
        yIdx = yIdx + 1;
        y{yIdx} = b{seqIdx};
    else   % Even index
        xIdx = xIdx + 1;
        x{xIdx} = b{seqIdx};
    end
end

% % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % % %
blockTag = [];
for i=1:length(b)
    % blockTag = [blockTag, repmat('z', 1, numel(z{i}))];
    if mod(i,2)==0
        blockTag = [blockTag, repmat('x', 1, numel(b{i}))];
    else
        blockTag = [blockTag, repmat('y', 1, numel(b{i}))];
    end
end

xylist = blockTag([diff(blockTag) ~= 0, true]);


if option ==1 % uses the length of y
    k = length(y);
elseif option == 2 % splits the number of blocks in half, rounds down
    k = floor(length(b)/2);
elseif option == 3 % Counts the 1s and splits between blocks that would make for most even split of 1s
    differences = [];
    for i=1:length(xylist)-1
        temp_presplit = {};
        temp_postsplit = {};
        for j=1:i
            temp_presplit{j} = b{j};
        end
        for j=i+1:length(xylist)
            temp_postsplit{j} = b{j};
        end
        precount = countOnes(temp_presplit);
        postcount = countOnes(temp_postsplit);
        differences(i) = abs(precount-postcount);
    end
    [~, k] = min(differences);
elseif option == 4 % counts the 1s in y blocks before split and in xs after split, picks k based on which split would be most even
    differences = [];
    for i=1:length(xylist)-1
        temp_presplit = {};
        temp_postsplit = {};
        yidc_list = find(xylist(1:i)=='y');
        xidc_list = find(xylist=='x');
        for j=1:length(yidc_list)
            temp_presplit{j} = b{yidc_list(j)};
        end
        for j=1:length(xidc_list)
            if xidc_list(j)<=i
                continue
            end
            temp_postsplit{j} = b{xidc_list(j)};
        end
        precount = countOnes(temp_presplit);
        postcount = countOnes(temp_postsplit);

        differences(i) = abs(precount-postcount);
    end
    [~, k] = min(differences);
elseif option == 5 % counts all the 1s in y blocks and 1 for each x before split and all 1s in xs and 1 for each y after split, picks k based on which split would be most even
    differences = [];
    for i=1:length(xylist)-1
        temp_presplit = {};
        temp_postsplit = {};
        yidc_list = find(xylist=='y');
        xidc_list = find(xylist=='x');
        for j=1:length(yidc_list)
            if yidc_list(j)<=i   % before split counts a 1 in y
                temp_presplit{j} = b{yidc_list(j)}; 
            else     % after split counts 1 for each y
                id = length(temp_postsplit);
                temp_postsplit{id+1} = [1];
            end
        end
        for j=1:length(xidc_list)
            if xidc_list(j)<=i
                id = length(temp_presplit);
                temp_presplit{id+1} = [1];
            else
                id = length(temp_postsplit);
                temp_postsplit{id+1} = b{xidc_list(j)};
            end
        end
        precount = countOnes(temp_presplit);
        postcount = countOnes(temp_postsplit);

        differences(i) = abs(precount-postcount);
    end
    [~, k] = min(differences);
elseif option == 6 % splits between blocks closest to n/2
    sum = [0];
    for i=1:length(b)
        sum = [sum,sum(end)+length(b{i})];
    end
    [~,~,k] = histcounts(n/2,sum);
end



% Build BPrime
BPrime = [];
blockTagPrime = [];   % 'z','x','y'

if mod(k,2)==0   % Ensure that last block of B' is y
    kPrimeEnd = k-1;   % last index included in BPrime
    k2PrimeStart = k;    % first index included in B2Prime
else
    kPrimeEnd = k;
    k2PrimeStart = k+1;
end

for i = 1:kPrimeEnd
    % Add z-block
    BPrime = [BPrime, z{i}];
    blockTagPrime = [blockTagPrime, repmat('z', 1, numel(z{i}))];

    % Add b-block
    BPrime = [BPrime, b{i}];

    if mod(i,2)==0
        blockTagPrime = [blockTagPrime, repmat('x', 1, numel(b{i}))];
    else
        blockTagPrime = [blockTagPrime, repmat('y', 1, numel(b{i}))];
    end
end

% Build B2Prime
B2Prime = [];
blockTag2Prime = [];   % 'z','x','y'

for i=k2PrimeStart:m
    % Add z-block
    B2Prime = [B2Prime, z{i}];
    blockTag2Prime = [blockTag2Prime, repmat('z',1,numel(z{i}))];

    % Add b-block
    B2Prime = [B2Prime, b{i}];

    if mod(i,2)==0
        blockTag2Prime = [blockTag2Prime, repmat('x',1,numel(b{i}))];
    else
        blockTag2Prime = [blockTag2Prime, repmat('y',1,numel(b{i}))];
    end
end

% Add final z-block
B2Prime = [B2Prime, z{m+1}];
blockTag2Prime = [blockTag2Prime, repmat('z',1,numel(z{m+1}))];
