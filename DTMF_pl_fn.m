%% DTMF信号产生与接收系统
% 实验7 数字信号处理：DTMF信号的产生与接收

function DTMF_pl_fn()
    % 创建主窗口
    fig = figure('Name', 'DTMF信号产生与接收系统', ...
        'NumberTitle', 'off', ...
        'Position', [100, 100, 1000, 700], ...
        'Resize', 'on', ...
        'Color', [0.94, 0.94, 0.94]);
    
    % 初始化参数
    Fs = 8000;          % 采样频率 8000Hz
    duration = 0.05;    % 50ms持续时间
    dialedNumber = '';  % 拨号号码
    signalHistory = []; % 信号历史记录
    decodedSequence = ''; % 解码结果
    
    % DTMF频率表
    rowFreqs = [697, 770, 852, 941];     % 行频率
    colFreqs = [1209, 1336, 1477, 1633]; % 列频率
    
    % 按键映射矩阵
    keys = ['1', '2', '3', 'A';
            '4', '5', '6', 'B';
            '7', '8', '9', 'C';
            '*', '0', '#', 'D'];
    
    %% 创建标题和状态区域
    % 标题
    uicontrol('Style', 'text', ...
        'Position', [300, 660, 400, 30], ...
        'String', 'DTMF信号产生与接收系统', ...
        'FontSize', 16, ...
        'FontWeight', 'bold', ...
        'ForegroundColor', [0, 0.3, 0.6], ...
        'BackgroundColor', [0.94, 0.94, 0.94]);
    
    % 实验信息
    infoText = uicontrol('Style', 'text', ...
        'Position', [50, 620, 900, 30], ...
        'String', '实验7：数字信号处理 - DTMF信号的产生与接收', ...
        'FontSize', 11, ...
        'FontWeight', 'bold', ...
        'ForegroundColor', [0.5, 0, 0], ...
        'BackgroundColor', [0.94, 0.94, 0.94]);
    
    %% 创建拨号显示区域
    uicontrol('Style', 'text', ...
        'Position', [50, 580, 100, 25], ...
        'String', '拨号号码:', ...
        'FontSize', 11, ...
        'FontWeight', 'bold', ...
        'BackgroundColor', [0.94, 0.94, 0.94], ...
        'HorizontalAlignment', 'left');
    
    dialedText = uicontrol('Style', 'edit', ...
        'Position', [150, 580, 300, 25], ...
        'String', '', ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'ForegroundColor', [0, 0.5, 0], ...
        'BackgroundColor', [1, 1, 1], ...
        'Enable', 'inactive');
    
    %% 创建解码显示区域
    uicontrol('Style', 'text', ...
        'Position', [50, 545, 100, 25], ...
        'String', '解码结果:', ...
        'FontSize', 11, ...
        'FontWeight', 'bold', ...
        'BackgroundColor', [0.94, 0.94, 0.94], ...
        'HorizontalAlignment', 'left');
    
    decodedText = uicontrol('Style', 'edit', ...
        'Position', [150, 545, 300, 25], ...
        'String', '', ...
        'FontSize', 12, ...
        'FontWeight', 'bold', ...
        'ForegroundColor', [0, 0, 0.8], ...
        'BackgroundColor', [1, 1, 1], ...
        'Enable', 'inactive');
    
    %% 创建状态显示
    statusText = uicontrol('Style', 'text', ...
        'Position', [50, 510, 900, 25], ...
        'String', '就绪 - 请点击拨号键盘上的按键', ...
        'FontSize', 10, ...
        'ForegroundColor', [0.6, 0.2, 0], ...
        'BackgroundColor', [0.94, 0.94, 0.94], ...
        'HorizontalAlignment', 'left');
    
    %% 创建拨号键盘（4x4布局）
    % 按键标签
    buttonLabels = {'1', '2', '3', 'A';
                    '4', '5', '6', 'B';
                    '7', '8', '9', 'C';
                    '*', '0', '#', 'D'};
    
    % 按键背景色
    buttonColors = [0.9, 0.95, 1.0];  % 浅蓝色
    
    % 创建16个按键
    buttons = cell(4, 4);
    for row = 1:4
        for col = 1:4
            xPos = 50 + (col-1)*70;
            yPos = 400 - (row-1)*70;
            
            buttons{row, col} = uicontrol('Style', 'pushbutton', ...
                'Position', [xPos, yPos, 60, 60], ...
                'String', buttonLabels{row, col}, ...
                'FontSize', 14, ...
                'FontWeight', 'bold', ...
                'BackgroundColor', buttonColors, ...
                'Callback', @(src, event) dialButtonCallback(buttonLabels{row, col}));
        end
    end
    
    %% 创建功能按钮区域
    % 清除按钮
    clearBtn = uicontrol('Style', 'pushbutton', ...
        'Position', [50, 100, 80, 35], ...
        'String', '清除', ...
        'FontSize', 11, ...
        'Callback', @clearCallback);
    
    % 拨号按钮（播放整个序列）
    dialBtn = uicontrol('Style', 'pushbutton', ...
        'Position', [150, 100, 80, 35], ...
        'String', '拨号', ...
        'FontSize', 11, ...
        'Callback', @dialCallback);
    
    % 解码按钮
    decodeBtn = uicontrol('Style', 'pushbutton', ...
        'Position', [250, 100, 80, 35], ...
        'String', '解码', ...
        'FontSize', 11, ...
        'Callback', @decodeCallback);
    
    %% 创建波形显示区域
    % 时域波形图
    axTime = axes('Position', [0.55, 0.45, 0.4, 0.25]);
    title('时域波形');
    xlabel('时间 (ms)');
    ylabel('幅度');
    grid on;
    
    % 频域波形图
    axFreq = axes('Position', [0.55, 0.12, 0.4, 0.25]);
    title('频谱图');
    xlabel('频率 (Hz)');
    ylabel('幅度');
    grid on;
    
    %% 回调函数定义
    
    % 拨号按键回调函数
    function dialButtonCallback(key)
        set(statusText, 'String', sprintf('正在发送: %s', key));
        
        % 更新拨号号码
        dialedNumber = [dialedNumber, key];
        set(dialedText, 'String', dialedNumber);
        
        % 根据按键确定频率
        [rowIdx, colIdx] = findKeyIndices(key);
        if isempty(rowIdx) || isempty(colIdx)
            set(statusText, 'String', '错误: 无效按键');
            return;
        end
        
        % 获取频率
        rowFreq = rowFreqs(rowIdx);
        colFreq = colFreqs(colIdx);
        
        % 生成DTMF信号
        [signal, time] = generateDTMFSignal(rowFreq, colFreq, Fs, duration);

        sound(signal, Fs);  % 播放当前按键的DTMF拨号音
        
        % 存储信号历史（添加10ms静音间隔）
        silence = zeros(1, round(0.01 * Fs));  % 10ms静音间隔
        if isempty(signalHistory)
            signalHistory = [signal, silence];
        else
            signalHistory = [signalHistory, signal, silence];
        end
        

        
        % 显示时域波形
        axes(axTime);
        plot(time * 1000, signal, 'b-', 'LineWidth', 1.5);
        title(sprintf('按键 %s 的时域波形', key));
        xlabel('时间 (ms)');
        ylabel('幅度');
        xlim([0, duration * 1000]);
        ylim([-2.2, 2.2]);
        grid on;
        
        % 显示频域波形
        N = length(signal);
        Y = fft(signal);
        P2 = abs(Y/N);
        P1 = P2(1:floor(N/2)+1);
        P1(2:end-1) = 2 * P1(2:end-1);
        f = Fs * (0:floor(N/2)) / N;
        
        axes(axFreq);
        bar(f, P1, 'FaceColor', [0.2, 0.6, 0.8], 'EdgeColor', 'none');
        title(sprintf('按键 %s 的频谱图', key));
        xlabel('频率 (Hz)');
        ylabel('幅度');
        xlim([0, 2000]);
        grid on;
        
        % 标记频率成分
        hold on;
        plot([rowFreq, colFreq], [0, 0], 'rv', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
        text(rowFreq, max(P1)*0.1, sprintf('%.0fHz', rowFreq), ...
            'FontSize', 9, 'FontWeight', 'bold', 'Color', 'r', 'HorizontalAlignment', 'center');
        text(colFreq, max(P1)*0.1, sprintf('%.0fHz', colFreq), ...
            'FontSize', 9, 'FontWeight', 'bold', 'Color', 'r', 'HorizontalAlignment', 'center');
        hold off;
        
        set(statusText, 'String', sprintf('已发送按键 %s (行频: %.0f Hz, 列频: %.0f Hz)', key, rowFreq, colFreq));
    end

    % 查找按键在矩阵中的位置
    function [rowIdx, colIdx] = findKeyIndices(key)
        rowIdx = [];
        colIdx = [];
        
        for i = 1:4
            for j = 1:4
                if ischar(key) && strcmp(keys(i, j), key)
                    rowIdx = i;
                    colIdx = j;
                    return;
                elseif isnumeric(key) && strcmp(keys(i, j), num2str(key))
                    rowIdx = i;
                    colIdx = j;
                    return;
                end
            end
        end
    end

    % 生成DTMF信号函数
    function [signal, time] = generateDTMFSignal(rowFreq, colFreq, Fs, duration)
        % 生成50ms的DTMF信号
        n = 0:round(Fs * duration) - 1;
        % 合成两个正弦波
        signal = sin(2 * pi * n * rowFreq / Fs) + sin(2 * pi * n * colFreq / Fs);
        time = n / Fs;
        
        % 归一化信号（避免削波）
        signal = signal / max(abs(signal)) * 0.8;
    end

    % 清除回调函数
    function clearCallback(~, ~)
        dialedNumber = '';
        signalHistory = [];
        decodedSequence = '';
        
        set(dialedText, 'String', '');
        set(decodedText, 'String', '');
        set(statusText, 'String', '已清除所有记录');
        
        % 清除图形
        cla(axTime);
        cla(axFreq);
        
        % 重置图形标题
        title(axTime, '时域波形');
        title(axFreq, '频谱图');
        xlabel(axTime, '时间 (ms)');
        ylabel(axTime, '幅度');
        xlabel(axFreq, '频率 (Hz)');
        ylabel(axFreq, '幅度');
        grid(axTime, 'on');
        grid(axFreq, 'on');
    end

    % 拨号回调函数（播放整个序列）
    function dialCallback(~, ~)
        if isempty(signalHistory)
            set(statusText, 'String', '错误: 无拨号记录');
            return;
        end
        
        if isempty(dialedNumber)
            set(statusText, 'String', '错误: 未拨号');
            return;
        end
        
        set(statusText, 'String', sprintf('正在播放拨号序列: %s', dialedNumber));
        
        sound(signalHistory, Fs);  % 播放完整拨号序列的音频
        
        % 显示完整拨号序列的时域波形
        axes(axTime);
        plot((1:length(signalHistory)) / Fs, signalHistory, 'b-', 'LineWidth', 1);
        title('完整拨号序列时域波形');
        xlabel('时间 (s)');
        ylabel('幅度');
        grid on;
    end

    % 解码回调函数
    function decodeCallback(~, ~)
        if isempty(signalHistory)
            set(statusText, 'String', '错误: 无信号可解码');
            return;
        end
        
        set(statusText, 'String', '正在解码DTMF信号...');
        
        % 分割信号进行逐个解码
        signal = signalHistory;
        segmentLength = round((duration + 0.01) * Fs);  % 信号长度 + 静音间隔
        numSegments = floor(length(signal) / segmentLength);
        
        decodedSequence = '';
        
        for i = 1:numSegments
            startIdx = (i-1) * segmentLength + 1;
            endIdx = min(i * segmentLength, length(signal));
            segment = signal(startIdx:endIdx);
            
            % 解码单个DTMF信号（使用Goertzel算法）
            detectedKey = decodeDTMFSignal(segment, Fs, rowFreqs, colFreqs, keys);
            
            if ~isempty(detectedKey)
                decodedSequence = [decodedSequence, detectedKey];
            end
        end
        
        % 显示解码结果
        set(decodedText, 'String', decodedSequence);
        
        % 比较拨号和解码结果
        if strcmp(dialedNumber, decodedSequence)
            set(statusText, 'String', '解码成功! 拨号与解码结果一致');
        else
            set(statusText, 'String', sprintf('解码完成。拨号: %s, 解码: %s', dialedNumber, decodedSequence));
        end
    end

    % DTMF信号解码函数（使用Goertzel算法）
    function detectedKey = decodeDTMFSignal(signal, Fs, rowFreqs, colFreqs, keys)
        N = length(signal);
        detectedKey = '';
        
        % 使用Goertzel算法检测各频率分量
        rowAmps = zeros(1, length(rowFreqs));
        colAmps = zeros(1, length(colFreqs));
        
        % 检测行频率
        for i = 1:length(rowFreqs)
            freq = rowFreqs(i);
            rowAmps(i) = goertzelFilter(signal, freq, Fs);
        end
        
        % 检测列频率
        for i = 1:length(colFreqs)
            freq = colFreqs(i);
            colAmps(i) = goertzelFilter(signal, freq, Fs);
        end
        
        % 找到幅度最大的行频率和列频率
        [maxRowAmp, rowIdx] = max(rowAmps);
        [maxColAmp, colIdx] = max(colAmps);
        
        % 检查是否超过阈值（避免噪声误判）
        threshold = 0.1 * max([max(rowAmps), max(colAmps)]);
        if maxRowAmp > threshold && maxColAmp > threshold
            detectedKey = keys(rowIdx, colIdx);
        end
    end

    % Goertzel算法实现
    function power = goertzelFilter(signal, targetFreq, Fs)
        N = length(signal);
        k = round(targetFreq * N / Fs);
        omega = 2 * pi * k / N;
        coeff = 2 * cos(omega);
        
        s0 = 0;
        s1 = 0;
        s2 = 0;
        
        for n = 1:N
            s0 = signal(n) + coeff * s1 - s2;
            s2 = s1;
            s1 = s0;
        end
        
        % 计算功率
        power = s1^2 + s2^2 - coeff * s1 * s2;
    end

    % 初始化显示
    set(statusText, 'String', '系统就绪 - 点击按键开始拨号');
end