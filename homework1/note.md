## Poisson Disk Sampling vs Uniform Disk Sampling

泊松盘采样生成蓝噪声。

`uniformDiskSamples` 和 `poissonDiskSamples` 是两种不同的采样策略，它们的主要区别如下：

## Poisson Disk Sampling (泊松盘采样)

```glsl
void poissonDiskSamples(const in vec2 randomSeed) {
    float ANGLE_STEP = PI2 * float(NUM_RINGS) / float(NUM_SAMPLES);
    float INV_NUM_SAMPLES = 1.0 / float(NUM_SAMPLES);

    float angle = rand_2to1(randomSeed) * PI2;
    float radius = INV_NUM_SAMPLES;
    float radiusStep = radius;

    for(int i = 0; i < NUM_SAMPLES; i++) {
        poissonDisk[i] = vec2(cos(angle), sin(angle)) * pow(radius, 0.75);
        radius += radiusStep;
        angle += ANGLE_STEP;
    }
}
```

**特点：**
- 采样点分布更加均匀
- 点与点之间保持最小距离，避免聚集
- 采样点分布具有蓝噪声特性（较少低频噪声）
- 更适合高质量的PCF滤波

## Uniform Disk Sampling (均匀圆盘采样)

```glsl
void uniformDiskSamples(const in vec2 randomSeed) {
    float randNum = rand_2to1(randomSeed);
    float sampleX = rand_1to1(randNum);
    float sampleY = rand_1to1(sampleX);

    float angle = sampleX * PI2;
    float radius = sqrt(sampleY);

    for(int i = 0; i < NUM_SAMPLES; i++) {
        poissonDisk[i] = vec2(radius * cos(angle), radius * sin(angle));

        sampleX = rand_1to1(sampleY);
        sampleY = rand_1to1(sampleX);

        angle = sampleX * PI2;
        radius = sqrt(sampleY);
    }
}
```

**特点：**
- 采样点在整个圆盘区域内随机分布
- 可能出现点聚集或空洞区域
- 实现相对简单
- 分布不如泊松盘采样均匀

## 视觉效果对比

1. **Poisson Disk Sampling**：
   - 阴影边缘更加平滑自然
   - 较少出现明显的采样模式
   - 更适合高质量渲染

2. **Uniform Disk Sampling**：
   - 可能出现不规则的噪点模式
   - 在某些区域可能出现过度采样或欠采样
   - 计算稍微简单一些

在实际应用中，Poisson Disk Sampling通常会产生更好的视觉效果，特别是在软阴影渲染中。


在着色器中生成随机数确实有一些技巧和最佳实践，特别是在GLSL这样的环境中。以下是主要的技巧：

## 1. 哈希函数设计技巧

```glsl
// 当前使用的2D随机数生成器
highp float rand_2to1(vec2 uv) {
    // 使用magic numbers创建良好的哈希分布
    const highp float a = 12.9898, b = 78.233, c = 43758.5453;
    highp float dt = dot(uv.xy, vec2(a, b)), sn = mod(dt, PI);
    return fract(sin(sn) * c);
}
```

技巧要点：
- 使用**无理数系数**（如12.9898, 78.233）避免周期性
- 使用`sin()`函数创造非线性变换
- 乘以大数值（43758.5453）增加数值敏感度

## 2. 不同维度的随机数生成

```glsl
// 1D到1D映射
highp float rand_1to1(highp float x) {
    return fract(sin(x) * 10000.0);
}

// 2D到1D映射
highp float rand_2to1(vec2 uv) {
    const highp float a = 12.9898, b = 78.233, c = 43758.5453;
    highp float dt = dot(uv.xy, vec2(a, b)), sn = mod(dt, PI);
    return fract(sin(sn) * c);
}
```

## 3. 随机数质量优化技巧

### 避免明显的模式
```glsl
// 较差的实现 - 容易出现明显模式
float badRand(vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

// 更好的实现 - 加入偏移和调制
float betterRand(vec2 st) {
    highp float dt = dot(st.xy, vec2(12.9898, 78.233));
    highp float sn = mod(dt, 3.141592653589793); // 使用PI调制
    return fract(sin(sn) * 43758.5453);
}
```

## 4. 采样种子选择技巧

在 `PCF` 函数中：
```glsl
float PCF(sampler2D shadowMap, vec4 coords) {
    // 使用固定种子
    poissonDiskSamples(vec2(1, 2));  // 固定种子，每次结果一致
    
    // 或者使用变化的种子获得不同结果
    // poissonDiskSamples(coords.xy);  // 基于像素位置的种子
}
```

## 5. 多样化采样策略

```glsl
// 基于屏幕坐标的变化种子
vec2 getJitterSeed(vec2 fragCoord) {
    return fragCoord + vec2(0.5);  // 小偏移避免边缘问题
}

// 基于时间的变化（如果有时间uniform）
vec2 getTimeBasedSeed(vec2 fragCoord, float time) {
    return fragCoord + vec2(time, time * 0.7);  // 不同比例的时间偏移
}
```

## 6. 实际应用建议

### 对于阴影采样：
```glsl
void betterPCF(sampler2D shadowMap, vec4 coords) {
    // 使用像素坐标作为种子，每个像素有不同的采样模式
    vec2 seed = coords.xy * 2048.0;  // 基于分辨率调整
    poissonDiskSamples(seed);
    
    // 或者加入帧编号实现时间抗锯齿（如果有帧计数uniform）
    // poissonDiskSamples(seed + vec2(frameCount, frameCount * 0.618));
}
```

## 7. 注意事项

1. **性能考虑**：复杂的哈希函数会影响性能
2. **精度问题**：在移动设备上注意浮点精度限制
3. **一致性要求**：某些场合需要相同输入产生相同输出
4. **分布均匀性**：确保生成的随机数在[0,1]范围内均匀分布

这些技巧可以帮助你在着色器中生成质量更高、更适合特定用途的随机数。