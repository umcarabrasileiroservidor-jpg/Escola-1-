/**
 * Retorna a data no fuso local no formato YYYY-MM-DD.
 * (Date.toISOString() usa UTC e pode "pular" para o dia seguinte à noite.)
 */
export function dataLocalISO(date: Date): string {
  const ano = date.getFullYear();
  const mes = String(date.getMonth() + 1).padStart(2, '0');
  const dia = String(date.getDate()).padStart(2, '0');
  return `${ano}-${mes}-${dia}`;
}
