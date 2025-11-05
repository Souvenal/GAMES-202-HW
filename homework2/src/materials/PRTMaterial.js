class PRTMaterial extends Material {

    constructor(vertexShader, fragmentShader) {
        let PrecomputeLRGB = getMat3ValueFromRGB(precomputeL[guiParams.envmapId]);

        super({
            'uPrecomputeLR': { type: 'updatedInRealTime', value: PrecomputeLRGB[0] },
            'uPrecomputeLG': { type: 'updatedInRealTime', value: PrecomputeLRGB[1] },
            'uPrecomputeLB': { type: 'updatedInRealTime', value: PrecomputeLRGB[2] }
        }, [
            'aPrecomputeLT'
        ], vertexShader, fragmentShader, null);
    }
}

async function buildPRTMaterial(vertexPath, fragmentPath) {
    let vertexShader = await getShaderString(vertexPath);
    let fragmentShader = await getShaderString(fragmentPath);

    return new PRTMaterial(vertexShader, fragmentShader);
}