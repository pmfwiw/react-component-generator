import { describe, it, expect } from 'vitest';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { LivePreview } from './LivePreview';

describe('LivePreview', () => {
  const mockCode = `
    function Button() {
      return <button>Click me</button>;
    }
    render(<Button />);
  `;

  it('렌더링 영역에 반응형 뷰 버튼이 있어야 한다', () => {
    render(<LivePreview code={mockCode} />);

    expect(screen.getByText('모바일')).toBeInTheDocument();
    expect(screen.getByText('태블릿')).toBeInTheDocument();
    expect(screen.getByText('데스크탑')).toBeInTheDocument();
  });

  it('초기 뷰포트는 데스크탑이어야 한다', () => {
    render(<LivePreview code={mockCode} />);

    const desktopBtn = screen.getByText('데스크탑');
    expect(desktopBtn).toHaveClass('viewport-btn--active');
  });

  it('모바일 버튼 클릭하면 뷰포트가 모바일로 변경된다', async () => {
    const user = userEvent.setup();
    render(<LivePreview code={mockCode} />);

    const mobileBtn = screen.getByText('모바일');
    await user.click(mobileBtn);

    expect(mobileBtn).toHaveClass('viewport-btn--active');
    expect(screen.getByText('데스크탑')).not.toHaveClass('viewport-btn--active');
  });

  it('태블릿 버튼 클릭하면 뷰포트가 태블릿으로 변경된다', async () => {
    const user = userEvent.setup();
    render(<LivePreview code={mockCode} />);

    const tabletBtn = screen.getByText('태블릿');
    await user.click(tabletBtn);

    expect(tabletBtn).toHaveClass('viewport-btn--active');
    expect(screen.getByText('데스크탑')).not.toHaveClass('viewport-btn--active');
  });

  it('렌더링 영역의 너비가 선택된 뷰포트에 따라 변한다', async () => {
    const user = userEvent.setup();
    const { container } = render(<LivePreview code={mockCode} />);

    let previewRender = container.querySelector('.preview-render') as HTMLElement;
    expect(previewRender.style.width).toBe('1024px');

    const mobileBtn = screen.getByText('모바일');
    await user.click(mobileBtn);

    previewRender = container.querySelector('.preview-render') as HTMLElement;
    expect(previewRender.style.width).toBe('375px');

    const tabletBtn = screen.getByText('태블릿');
    await user.click(tabletBtn);

    previewRender = container.querySelector('.preview-render') as HTMLElement;
    expect(previewRender.style.width).toBe('768px');
  });
});
