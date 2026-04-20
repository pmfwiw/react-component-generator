import { useState } from 'react';
import { LiveProvider, LivePreview as ReactLivePreview, LiveError } from 'react-live';
import type { Viewport } from '../types';
import { VIEWPORT_WIDTHS, VIEWPORT_LABELS } from '../types';

interface LivePreviewProps {
  code: string;
}

export function LivePreview({ code }: LivePreviewProps) {
  const [viewport, setViewport] = useState<Viewport>('desktop');
  const width = VIEWPORT_WIDTHS[viewport];

  return (
    <div className="preview-panel">
      <div className="panel-header">
        <h3>미리보기</h3>
        <div className="viewport-buttons">
          {(Object.keys(VIEWPORT_LABELS) as Viewport[]).map((vp) => (
            <button
              key={vp}
              className={`viewport-btn ${viewport === vp ? 'viewport-btn--active' : ''}`}
              onClick={() => setViewport(vp)}
              title={VIEWPORT_LABELS[vp]}
            >
              {VIEWPORT_LABELS[vp]}
            </button>
          ))}
        </div>
      </div>
      <div className="preview-content">
        <LiveProvider code={code} noInline>
          <div className="preview-render" style={{ width: `${width}px` }}>
            <ReactLivePreview />
          </div>
          <LiveError className="preview-error" />
        </LiveProvider>
      </div>
    </div>
  );
}
