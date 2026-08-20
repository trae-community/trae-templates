import { afterEach, describe, expect, it, vi } from 'vitest';

const pipelineFactory = vi.fn();

vi.mock('@huggingface/transformers', () => ({
  pipeline: pipelineFactory
}));

describe('local embeddings adapter', () => {
  afterEach(() => {
    pipelineFactory.mockReset();
    vi.resetModules();
  });

  it('loads the supported Hugging Face pipeline and returns normalized values', async () => {
    const extractor = vi.fn(async () => ({ data: new Float32Array([0.25, 0.75]) }));
    pipelineFactory.mockResolvedValue(extractor);

    const { generateEmbedding } = await import('./embeddings.js');
    const result = await generateEmbedding('hello world');

    expect(pipelineFactory).toHaveBeenCalledWith(
      'feature-extraction',
      'Xenova/all-MiniLM-L6-v2'
    );
    expect(extractor).toHaveBeenCalledWith('hello world', {
      pooling: 'mean',
      normalize: true
    });
    expect(result).toEqual([0.25, 0.75]);
  });
});
